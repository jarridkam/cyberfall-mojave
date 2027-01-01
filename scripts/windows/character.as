#include "../shared/oasis.as"

const uint status   = 0;
const uint perks    = 1;
const uint items    = 2;
const uint quests   = 3;
const uint standing = 4;
const uint map      = 5;
const uint pages    = 6;

const uint filters = 6;

bool  is_open    = false;
uint  page       = 0;
uint  filter     = 0;
uint  stat_at    = 0;
uint  perk_at    = 0;
uint  item_at    = 0;
uint  quest_at   = 0;
uint  faction_at = 0;
uint  top_row    = 0;

string FilterName(uint index)
{
    return index == 0 ? "ALL" : index == 1 ? "WEAPONS" : index == 2 ? "CLOTHES" : index == 3 ? "AID" : index == 4 ? "AMMO" : "MISC";
}

bool ShowsPockets(uint index)
{
    return index == items;
}

bool IsKept(Content::Prototype kind)
{
    return filter == 0 ? true
         : filter == 1 ? kind.weapon.exists
         : filter == 2 ? kind.garment.exists
         : filter == 3 ? kind.remedy.exists
         : filter == 4 ? IsAmmunition(kind)
         :               !kind.weapon.exists && !kind.garment.exists && !kind.remedy.exists && !IsAmmunition(kind);
}

uint ItemCount()
{
    uint count = 0;
    for (uint index = 0; index < player.items.size; index++)
    {
        count += IsKept(player.items[index].prototype) ? 1 : 0;
    }
    return count;
}

uint ItemIndex(uint row)
{
    for (uint index = 0; index < player.items.size; index++)
    {
        if (IsKept(player.items[index].prototype))
        {
            if (row == 0)
            {
                return index;
            }
            row--;
        }
    }
    return 0;
}

bool IsGoing(uint index)
{
    return Quest::ProgressOf(Quest::Known(index)) == Quest::Progress::active;
}

uint GoingCount()
{
    uint count = 0;
    for (uint index = 0; index < Quest::known_count; index++)
    {
        count += IsGoing(index) ? 1 : 0;
    }
    return count;
}

Content::Quest QuestAt(uint row)
{
    for (int turn = 0; turn < 2; turn++)
    {
        for (uint index = 0; index < Quest::known_count; index++)
        {
            if (IsGoing(index) == (turn == 0))
            {
                if (row == 0)
                {
                    return Quest::Known(index);
                }
                row--;
            }
        }
    }
    return Content::Quest();
}

bool IsKnown(Content::Faction faction)
{
    return !faction.hidden && faction.name != "";
}

Content::Faction KnownFaction(uint row)
{
    foreach (auto faction : Content::every_faction)
    {
        if (IsKnown(faction))
        {
            if (row == 0)
            {
                return faction;
            }
            row--;
        }
    }
    return Content::Faction();
}

uint FactionCount()
{
    uint count = 0;
    foreach (auto faction : Content::every_faction)
    {
        count += IsKnown(faction) ? 1 : 0;
    }
    return count;
}

uint RowCount()
{
    return page == status ? Attribute::count + Skill::count
         : page == perks  ? Perk::count
         : page == items  ? ItemCount()
         : page == quests ? Quest::known_count
         :                  FactionCount();
}

uint Picked()
{
    return page == status ? stat_at : page == perks ? perk_at : page == items ? item_at : page == quests ? quest_at : faction_at;
}

void Pick(uint row)
{
    if (page == status)
    {
        stat_at = row;
    }
    else if (page == perks)
    {
        perk_at = row;
    }
    else if (page == items)
    {
        item_at = row;
    }
    else if (page == quests)
    {
        quest_at = row;
    }
    else
    {
        faction_at = row;
    }
}

void SettlePick()
{
    Pick(RowCount() == 0 ? 0 : uint(Math::Minimum(Picked(), RowCount() - 1)));
}

void GoTo(uint wanted)
{
    if (wanted == map)
    {
        CloseMenu();
        Input::Press("base:map");
        return;
    }
    if (!is_open || ShowsPockets(wanted) != ShowsPockets(page))
    {
        if (ShowsPockets(wanted))
        {
            Input::menu_open = false;
            Inventory::Open();
        }
        else
        {
            Inventory::Close();
            Input::menu_open = true;
        }
    }
    top_row = !is_open || wanted != page ? 0 : top_row;
    is_open = true;
    page    = wanted;
    SettlePick();
}

void CloseMenu()
{
    Inventory::Close();
    Input::menu_open = false;
    is_open          = false;
}

void OpenQuests()
{
    GoTo(quests);
    for (uint index = 0; index < Quest::known_count; index++)
    {
        quest_at = QuestAt(index) == Quest::followed ? index : quest_at;
    }
}

void TurnFilter(uint wanted)
{
    filter  = wanted;
    item_at = 0;
    top_row = 0;
    Sound::Play("sound:tick");
}

void Act()
{
    if (RowCount() == 0)
    {
        return;
    }
    if (page == status && stat_at < Attribute::count)
    {
        Attribute::Spend(Attribute::Listed(stat_at));
    }
    else if (page == status)
    {
        Skill::Spend(Skill::Listed(stat_at - Attribute::count));
    }
    else if (page == perks)
    {
        Content::Perk wanted = Perk::Listed(perk_at);
        if (!Perk::Has(wanted) && !Perk::Take(wanted))
        {
            Ui::Notify(Perk::Meets(wanted) ? "No perk to choose yet" : "Needs " + Perk::Needs(wanted));
        }
    }
    else if (page == items)
    {
        Inventory::Use(ItemIndex(item_at));
    }
    else if (page == quests)
    {
        Content::Quest wanted = QuestAt(quest_at);
        if (wanted == Quest::followed)
        {
            Quest::FollowNothing();
        }
        else if (Quest::ProgressOf(wanted) == Quest::Progress::active)
        {
            Quest::Follow(wanted);
        }
    }
}

void HandlePockets(Content::Action action)
{
    uint index = ItemIndex(item_at);
    if (action == "base:menu_action_three")
    {
        TurnFilter((filter + 1) % filters);
    }
    if (RowCount() == 0)
    {
        return;
    }
    if (action == "base:menu_action")
    {
        Inventory::Drop(index);
    }
    else if (action == "base:menu_action_five")
    {
        Inventory::Mend(index);
    }
    for (uint slot = 0; slot <= 9; slot++)
    {
        if (action == "base:quickslot" + slot)
        {
            Inventory::PutOnBelt(index, slot);
        }
    }
}

void OnActionPressed(Content::Action action)
{
    if (!is_open)
    {
        if (Input::menu_open || Dialogue::is_active || player.is_down)
        {
            return;
        }
        if (action == "base:character_sheet")
        {
            GoTo(Perk::picks > 0 && Player::points == 0 && Perk::count > 0 ? perks : page);
        }
        else if (action == "base:journal")
        {
            OpenQuests();
        }
        return;
    }
    if (action == "base:character_sheet" || (action == "base:journal" && page == quests) || (action == "base:menu_back" && !ShowsPockets(page)))
    {
        CloseMenu();
    }
    else if (action == "base:journal")
    {
        OpenQuests();
    }
    else if (action == "base:inventory" && !ShowsPockets(page))
    {
        Input::menu_open = false;
        page             = items;
        top_row          = 0;
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        GoTo((page + (action == "base:menu_right" ? 1 : pages - 1)) % pages);
        Sound::Play("sound:tick");
    }
    else if ((action == "base:menu_up" || action == "base:menu_down") && RowCount() != 0)
    {
        Pick((Picked() + (action == "base:menu_down" ? 1 : RowCount() - 1)) % RowCount());
        Sound::Play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        Act();
    }
    else if (ShowsPockets(page))
    {
        HandlePockets(action);
    }
}

string StatName(uint index)
{
    return index < Attribute::count ? Attribute::Listed(index).name : Skill::Listed(index - Attribute::count).name;
}

int64 StatValue(uint index)
{
    return index < Attribute::count ? Attribute::Value(Attribute::Listed(index)) : Skill::Value(Skill::Listed(index - Attribute::count));
}

void DrawStats(float x, float y, float width, float height, string title, uint from, uint until)
{
    float u = Unit();
    Box(x, y, width, height);
    float row = Head(x + u * 8, y + u * 5, width - u * 16, title);
    for (uint index = from; index < until; index++)
    {
        if (Line(x + u * 8, row, width - u * 16, "", StatName(index), "", "" + StatValue(index), index == stat_at))
        {
            stat_at = index;
        }
        row += LineTall();
    }
}

string Signed(double value, uint decimals)
{
    return (value > 0 ? "+" : "") + Text::Fixed(value, decimals);
}

string EffectOf(Content::Influence influence, double above)
{
    return influence.skill.exists ? Signed(influence.each * above, 0) : influence.gives == "bonus:health" ? Signed(influence.each * above, 0) + " HP" : influence.gives == "bonus:stamina" ? Signed(influence.each * above, 0) + " ST" : Signed(influence.each * above * 100, 0) + "%";
}

void DrawEffects(Content::Attribute attribute, float x, float y, float width, float bottom)
{
    foreach (auto influence : Content::every_influence)
    {
        if (influence.attribute == attribute && y + Ui::line_height < bottom)
        {
            double above = Attribute::Value(attribute) - attribute.initial;
            y = Pair(x, y, width, influence.skill.exists ? influence.skill.name : influence.gives.name, EffectOf(influence, above), influence.each * above < 0 ? danger : above == 0 ? faint : lime);
        }
    }
}

void DrawHelpers(Content::Skill skill, float x, float y, float width, float bottom)
{
    foreach (auto influence : Content::every_influence)
    {
        if (influence.skill == skill && influence.attribute.exists && y + Ui::line_height < bottom)
        {
            double above = Attribute::Value(influence.attribute) - influence.attribute.initial;
            y = Pair(x, y, width, "From " + influence.attribute.name, EffectOf(influence, above), influence.each * above < 0 ? danger : above == 0 ? faint : lime);
        }
    }
}

void DrawStat(float x, float y, float width, float height)
{
    float u     = Unit();
    float inner = width - u * 16;
    Box(x, y, width, height);
    x += u * 8;
    if (RowCount() == 0)
    {
        return;
    }
    float row = Head(x, y + u * 5, inner, StatName(stat_at), lime);
    Bar(x, row + u * 2, inner, u * 6, StatValue(stat_at) / 100.0, lime);
    row += u * 13;
    if (stat_at < Attribute::count)
    {
        row = Words(x, row, inner, Attribute::Listed(stat_at).about) + u * 6;
        DrawEffects(Attribute::Listed(stat_at), x, row, inner, y + height - u * 18);
    }
    else
    {
        Content::Skill skill = Skill::Listed(stat_at - Attribute::count);
        row = Words(x, row, inner, skill.about) + u * 6;
        row = Pair(x, row, inner, "Learned", "" + Skill::Learned(skill));
        row = Pair(x, row, inner, "To the next point", Math::Floor(Skill::Progress(skill) * 100) + "%");
        DrawHelpers(skill, x, row, inner, y + height - u * 18);
    }
}

double MostHealth()
{
    return player.health.most + player.health.bonus;
}

void DrawStatus(float x, float y, float width, float height)
{
    float u      = Unit();
    float gap    = u * 4;
    float column = (width - gap * 2) / 3;
    float below  = Ui::height * 0.15;
    float middle = x + column + gap;
    DrawStats(x,                        y, column, height - below - gap, "Attributes", 0,                Attribute::count);
    DrawStat(middle,                    y, column, height - below - gap);
    DrawStats(x + (column + gap) * 2,   y, column, height,               "Skills",     Attribute::count, Attribute::count + Skill::count);
    y += height - below;
    Box(x,      y, column, below);
    Box(middle, y, column, below);
    float row = Pair(x + u * 8, y + u * 7, column - u * 16, "Level", "" + Player::level);
    row = Pair(x + u * 8, row, column - u * 16, "Points to spend", "" + Player::points, Player::points > 0 ? cyan : faint);
    row = Pair(x + u * 8, row, column - u * 16, "To the next level", Math::Floor(Player::level_progress * 100) + "%");
    Bar(x + u * 8, y + below - u * 12, column - u * 16, u * 5, Player::level_progress, lime);
    row = Pair(middle + u * 8, y + u * 7, column - u * 16, "Health", Math::Round(Math::Maximum(MostHealth() - player.health.lost, 0.0)) + " / " + Math::Round(MostHealth()));
    row = Pair(middle + u * 8, row, column - u * 16, Trade::money.name, "" + Trade::Coins(player));
    row = Pair(middle + u * 8, row, column - u * 16, "Carrying", Text::Fixed(WeightOfAll(), 1) + " kg");
    Bar(middle + u * 8, y + below - u * 12, column - u * 16, u * 5, 1 - player.health.lost / MostHealth(), player.health.lost > MostHealth() * 0.7 ? danger : lime);
}

void DrawPerks(float x, float y, float width, float height)
{
    float u      = Unit();
    float gap    = u * 4;
    float column = (width - gap) * 0.5;
    float other  = x + column + gap;
    float inner  = column - u * 16;
    Box(x,     y, column, height);
    Box(other, y, column, height);
    float top  = Head(x + u * 8, y + u * 5, inner, Perk::picks > 0 ? "Perks - " + Perk::picks + " to choose" : "Perks");
    uint  fits = LinesIn(y + height - top - u * 5);
    if (Perk::count == 0)
    {
        Words(x + u * 8, top, inner, "None yet.", faint);
        return;
    }
    top_row = FirstRow(top_row, perk_at, Perk::count, fits);
    Slide(x + column - u * 3, top, fits * LineTall(), top_row, fits, Perk::count);
    for (uint index = top_row; index < Perk::count && index < top_row + fits; index++)
    {
        Content::Perk shown = Perk::Listed(index);
        if (Line(x + u * 8, top, inner, "", shown.name, "", Perk::Has(shown) ? "YOURS" : Perk::Meets(shown) ? "" : "LOCKED", index == perk_at, Perk::Has(shown) ? lime : Perk::Meets(shown) ? cream : switched_off, Perk::Has(shown) ? lime : switched_off))
        {
            perk_at = index;
        }
        top += LineTall();
    }
    Content::Perk shown = Perk::Listed(perk_at);
    top = Head(other + u * 8, y + u * 5, inner, shown.name, lime);
    top = Words(other + u * 8, top + u * 2, inner, shown.about) + u * 8;
    top = Head(other + u * 8, top, inner, "Needs");
    top = Words(other + u * 8, top, inner, Perk::Needs(shown) == "" ? "Nothing" : Perk::Needs(shown), Perk::Meets(shown) ? lime : danger) + u * 10;
    Ui::font = "cyberfall:font_mid";
    if (Perk::Has(shown))
    {
        Ui::Text(other + u * 8, top, "THIS ONE IS YOURS", lime);
    }
    else if (Button(other + u * 8, top, inner, u * 22, KeysOf("base:menu_select") + " CHOOSE THIS ONE", true, Perk::CanTake(shown)))
    {
        Input::Press("base:menu_select");
    }
}

string BeltMark(Content::Prototype kind)
{
    for (uint slot = 0; slot <= 9; slot++)
    {
        if (player.belt.slot[slot] == kind)
        {
            return "  [" + slot + "]";
        }
    }
    return "";
}

double WeightOfAll()
{
    double sum = 0;
    foreach (ItemStack stack : player.items)
    {
        sum += stack.prototype.item.weight * stack.count;
    }
    return sum;
}

string Percent(double share)
{
    return "" + Math::Round(share * 100) + "%";
}

bool IsInUse(uint index)
{
    return Implant::IsFitted(index) ? true : player.items[index].prototype.garment.exists ? Inventory::IsWorn(index) : player.items[index].prototype.weapon.exists && player.held.exists && player.held.name == player.items[index].prototype.name;
}

string UseWords(Content::Prototype kind, bool is_on)
{
    return kind.weapon.exists ? (is_on ? "IN HAND" : "DRAW") : kind.garment.exists ? (is_on ? "TAKE OFF" : "PUT ON") : "USE";
}

void DrawItem(float x, float y, float width, float height, uint index)
{
    float              u     = Unit();
    float              inner = width - u * 16;
    ItemStack          stack = player.items[index];
    Content::Prototype kind  = stack.prototype;
    x += u * 8;
    float row = Head(x, y + u * 5, inner, kind.name, lime);
    ItemPicture(kind, x + u * 2, row + u * 2, inner - u * 4, height * 0.31);
    row = Words(x, row + height * 0.31 + u * 6, inner, AboutOf(kind)) + u * 4;
    Ui::Rectangle(x, row, inner, 1, Ui::Faded(copper, 0.4));
    row = Pair(x, row + u * 4, inner, "Kind", KindOf(kind));
    row = Pair(x, row, inner, "Weight", Text::Fixed(kind.item.weight, 1) + " kg");
    row = Pair(x, row, inner, "Value", "" + kind.item.value);
    if (stack.stolen)
    {
        row = Pair(x, row, inner, "Stolen from", stack.owner.exists ? stack.owner.name : "Somebody", danger);
    }
    if (kind.weapon.exists)
    {
        Content::Handling handling = kind.weapon.handling;
        row = Pair(x, row, inner, "Damage", "" + Math::Round(kind.weapon.damage) + (handling.pellets > 1 ? " x " + handling.pellets : ""));
        row = Pair(x, row, inner, "Range", Text::Fixed(handling.reach, handling.reach < 10 ? 1 : 0) + " m");
        row = Pair(x, row, inner, "Skill", handling.skill.exists ? handling.skill.name : "None");
        if (handling.magazine > 0)
        {
            row = Pair(x, row, inner, "Loaded", (handling.magazine - (stack.thing.exists ? stack.thing.weapon.spent : 0)) + " / " + handling.magazine);
        }
        row = Pair(x, row, inner, "Condition", Percent(1 - stack.wear), stack.wear > Content::RepairRules("base:repairs").worn_from ? danger : lime);
    }
    if (kind.implant.exists)
    {
        row = Pair(x, row, inner, "Place", kind.implant.slot.upper);
        row = Pair(x, row, inner, "Draws", kind.implant.power + " of " + Text::Fixed(Implant::power, 0));
        row = Pair(x, row, inner, "Condition", Percent(1 - stack.wear), stack.wear > 0.5 ? danger : lime);
        row = Pair(x, row, inner, IsInUse(index) ? "Built in" : "A doctor builds it in", "");
    }
    Ui::font = "cyberfall:font_mid";
    if ((kind.weapon.exists || kind.garment.exists || kind.remedy.exists) && Button(x, y + height - u * 26, inner, u * 20, KeysOf("base:menu_select") + " " + UseWords(kind, IsInUse(index)), true, !kind.weapon.exists || !IsInUse(index)))
    {
        Input::Press("base:menu_select");
    }
}

bool ShowsClothes()
{
    for (uint slot = 0; slot < Inventory::slots; slot++)
    {
        if (Inventory::Worn(slot).exists && Inventory::Worn(slot).garment.picture != "")
        {
            return true;
        }
    }
    return false;
}

void DrawPictures(bool bodies, float x, float y, float tall)
{
    for (uint slot = 0; slot < Inventory::slots; slot++)
    {
        Object garment = Inventory::Worn(slot);
        if (garment.exists && garment.garment.picture != "" && garment.garment.body.exists == bodies && !Inventory::IsCovered(slot))
        {
            Ui::Picture(Inventory::PictureOf(slot), x, y, tall * 0.5, tall);
        }
    }
}

void DrawSlot(float x, float y, float width, float tall, string icon, string name, string worn, bool covered = false)
{
    float u = Unit();
    Box(x, y, tall, tall, worn == "" ? copper_muted : copper);
    Icon(icon, x + tall * 0.2, y + tall * 0.2, tall * 0.6, worn == "" ? switched_off : amber);
    Ui::font = "cyberfall:font_small";
    Ui::Text(x + tall + u * 5, y + tall * 0.1, name, rose);
    Ui::font = "cyberfall:font_page";
    Ui::Wrapped(x + tall + u * 5, y + tall * 0.1 + u * 9, width - tall - u * 5, worn == "" ? "-" : covered ? worn + " (covered)" : worn, worn == "" ? switched_off : lime);
}

void DrawWorn(float x, float y, float width, float height)
{
    float u     = Unit();
    float slots = width * 0.5;
    float place = Math::Minimum(Ui::height * 0.066, (height - u * 24) / (Inventory::slots + 1) - u * 4);
    float row   = Head(x + u * 8, y + u * 5, width - u * 16, "Equipment") + u * 2;
    float tall  = Math::Minimum(y + height - row - u * 6, (width - slots - u * 6) * 2);
    if (ShowsClothes())
    {
        DrawPictures(true,  x + u * 4 + (width - slots - u * 4 - tall * 0.5) * 0.5, row + (y + height - row - u * 6 - tall) * 0.5, tall);
        DrawPictures(false, x + u * 4 + (width - slots - u * 4 - tall * 0.5) * 0.5, row + (y + height - row - u * 6 - tall) * 0.5, tall);
    }
    else
    {
        Icon("character", x + u * 12, y + height * 0.35, width - slots - u * 24, copper_dark);
    }
    x    += width - slots;
    DrawSlot(x, row, slots - u * 6, place, player.held.exists ? IconOf(player.held.prototype) : "hand", "In hand", player.held.exists ? player.held.name : "");
    for (uint slot = 0; slot < Inventory::slots; slot++)
    {
        row += place + u * 6;
        DrawSlot(x, row, slots - u * 6, place, Inventory::Worn(slot).exists ? SlotIcon(Inventory::Worn(slot).garment.slot) : "outfit", Inventory::SlotName(slot), Inventory::Worn(slot).exists ? Inventory::Worn(slot).name : "", Inventory::IsCovered(slot));
    }
}

void DrawFilters(float x, float y, float width, float height)
{
    float wide = width / filters;
    Ui::font = "cyberfall:font_small";
    for (uint index = 0; index < filters; index++)
    {
        if (index == filter)
        {
            Ui::Cut(x + index * wide, y, wide, height, Unit() * 1.6, lime);
        }
        Ui::Text(x + (index + 0.5) * wide - Ui::TextWidth(FilterName(index)) * 0.5, y + (height - Ui::line_height) * 0.5, FilterName(index), index == filter ? ink : Input::IsOver(x + index * wide, y, wide, height) ? cream : rose);
        if (Input::IsClicked(x + index * wide, y, wide, height))
        {
            TurnFilter(index);
        }
    }
    Ui::Outline(x, y, width, height, Unit() * 1.6, 1, copper_muted);
}

void DrawItems(float x, float y, float width, float height)
{
    float u     = Unit();
    float gap   = u * 4;
    float list  = (width - gap * 2) * 0.4;
    float shown = (width - gap * 2) * 0.25;
    float inner = list - u * 16;
    uint  count = ItemCount();
    Box(x,                           y, list,                         height);
    Box(x + list + gap,              y, shown,                        height);
    Box(x + list + shown + gap * 2,  y, width - list - shown - gap * 2, height);
    DrawWorn(x + list + shown + gap * 2, y, width - list - shown - gap * 2, height);
    DrawFilters(x + u * 5, y + u * 5, list - u * 10, u * 13);
    float row  = ListHead(x + u * 8, y + u * 23, inner, "ITEM", "QTY", "WT");
    uint  fits = LinesIn(y + height - row - u * 5);
    if (count == 0)
    {
        Words(x + u * 8, row, inner, "Nothing of this kind.", faint);
        return;
    }
    top_row = FirstRow(top_row, item_at, count, fits);
    Slide(x + list - u * 3, row, fits * LineTall(), top_row, fits, count);
    for (uint line = top_row; line < count && line < top_row + fits; line++)
    {
        ItemStack stack = player.items[ItemIndex(line)];
        if (Line(x + u * 8, row, inner, IconOf(stack.prototype), stack.prototype.name + BeltMark(stack.prototype) + (stack.stolen ? "  (stolen)" : ""), "" + stack.count, Text::Fixed(stack.prototype.item.weight * stack.count, 1), line == item_at, stack.stolen ? danger : IsInUse(ItemIndex(line)) ? lime : cream))
        {
            item_at = line;
        }
        row += LineTall();
    }
    DrawItem(x + list + gap, y, shown, height, ItemIndex(item_at));
}

string GroupWords(Content::Group group)
{
    return group.name + (Quest::NeededIn(group) == 0 ? "" : "   " + Quest::DoneIn(group) + " of " + Quest::NeededIn(group));
}

void DrawObjectives(Content::Quest quest, float x, float y, float width, float bottom)
{
    float          size = Ui::line_height * 0.7;
    Content::Group last;
    for (uint index = 0; index < Quest::ObjectiveCount(quest); index++)
    {
        Content::Objective objective = Quest::Objective(quest, index);
        Quest::Progress    progress  = Quest::ProgressOf(objective);
        Content::Group     group     = Quest::Heading(objective);
        string             words     = Quest::Words(objective) + (objective.optional ? " (optional)" : "");
        float              indent    = size + Unit() * 5;
        if (progress == Quest::Progress::unstarted || Quest::Words(objective) == "")
        {
            continue;
        }
        if (y + Ui::line_height + Ui::WrappedHeight(width - indent, words) > bottom)
        {
            return;
        }
        if (group.exists && group != last && group.name != "")
        {
            Ui::Text(x, y, GroupWords(group), violet);
            y += Ui::line_height * 1.3;
        }
        last = group;
        Tick(x, y + (Ui::line_height - size) * 0.5, size, progress == Quest::Progress::active ? lime : progress == Quest::Progress::failed ? danger : faint, progress == Quest::Progress::succeeded, progress == Quest::Progress::failed);
        y += Ui::Wrapped(x + indent, y, width - indent, words, progress == Quest::Progress::active ? lime : faint) + Unit() * 3.5;
    }
}

float DrawFold(float x, float y, float width, string words)
{
    float u = Unit();
    Ui::font = "cyberfall:font_mid";
    Ui::Line(x,         y + LineTall() * 0.4, x + u * 3, y + LineTall() * 0.6, Hair() * 1.6, lime);
    Ui::Line(x + u * 3, y + LineTall() * 0.6, x + u * 6, y + LineTall() * 0.4, Hair() * 1.6, lime);
    Ui::Text(x + u * 10, y + (LineTall() - Ui::line_height) * 0.5, words, lime);
    Ui::Rectangle(x, y + LineTall(), width, 1, Ui::Faded(copper, 0.4));
    return y + LineTall() + u * 3;
}

void DrawQuests(float x, float y, float width, float height)
{
    float u     = Unit();
    float gap   = u * 4;
    float list  = (width - gap) * 0.36;
    float other = x + list + gap;
    float wide  = width - list - gap;
    uint  going = GoingCount();
    Box(x,     y, list, height);
    Box(other, y, wide, height);
    if (Quest::known_count == 0)
    {
        Words(x + u * 8, y + u * 8, list - u * 16, "Nothing yet. Ask around, people in the districts know things.", faint);
        return;
    }
    uint fits = LinesIn(height - (LineTall() + u * 3) * 2 - u * 14);
    top_row = FirstRow(top_row, quest_at, Quest::known_count, fits);
    float row = DrawFold(x + u * 8, y + u * 5, list - u * 16, "ACTIVE (" + going + ")");
    for (uint index = top_row; index < Quest::known_count && index < top_row + fits; index++)
    {
        Content::Quest shown = QuestAt(index);
        if (index == uint(Math::Maximum(going, top_row)) && going < Quest::known_count)
        {
            row = DrawFold(x + u * 8, row + u * 4, list - u * 16, "COMPLETED (" + (Quest::known_count - going) + ")");
        }
        if (Line(x + u * 12, row, list - u * 20, shown == Quest::followed ? "marker" : "", Quest::Title(shown), "", Quest::ProgressOf(shown) == Quest::Progress::failed ? "FAILED" : "", index == quest_at, index < going ? cream : faint, danger))
        {
            quest_at = index;
        }
        row += LineTall();
    }
    Slide(x + list - u * 3, y + u * 8, height - u * 16, top_row, fits, Quest::known_count);
    Content::Quest shown = QuestAt(quest_at);
    float          inner = wide - u * 20;
    float          top   = Head(other + u * 10, y + u * 5, inner, Quest::Title(shown), lime);
    if (Quest::Story(shown) != "")
    {
        top = Words(other + u * 10, top + u * 2, inner, Quest::Story(shown)) + u * 9;
    }
    top = Head(other + u * 10, top, inner, "Objectives") + u * 2;
    Ui::font = "cyberfall:font_page";
    DrawObjectives(shown, other + u * 10, top, inner, y + height - u * 30);
    Ui::font = "cyberfall:font_mid";
    if (Quest::ProgressOf(shown) == Quest::Progress::active && Button(other + u * 10, y + height - u * 27, inner * 0.6, u * 20, KeysOf("base:menu_select") + (shown == Quest::followed ? " STOP FOLLOWING" : " FOLLOW THIS ONE"), true))
    {
        Input::Press("base:menu_select");
    }
}

void DrawStanding(float x, float y, float width, float height)
{
    float u      = Unit();
    float gap    = u * 4;
    float column = (width - gap) * 0.5;
    float other  = x + column + gap;
    float inner  = column - u * 16;
    uint  count  = FactionCount();
    Box(x,     y, column, height);
    Box(other, y, column, height);
    float top  = Head(x + u * 8, y + u * 5, inner, "Who you stand with");
    uint  fits = LinesIn(y + height - top - u * 5);
    if (count == 0)
    {
        Words(x + u * 8, top, inner, "Nobody knows your name yet.", faint);
        return;
    }
    top_row = FirstRow(top_row, faction_at, count, fits);
    Slide(x + column - u * 3, top, fits * LineTall(), top_row, fits, count);
    for (uint index = top_row; index < count && index < top_row + fits; index++)
    {
        Content::Faction shown = KnownFaction(index);
        if (Line(x + u * 8, top, inner, "", shown.name, "", Faction::Grade(shown), index == faction_at, Faction::IsHostile(shown) ? danger : cream, Faction::Standing(shown) < 0 ? danger : lime))
        {
            faction_at = index;
        }
        top += LineTall();
    }
    Content::Faction shown = KnownFaction(faction_at);
    int64            value = Faction::Standing(shown);
    top = Head(other + u * 8, y + u * 5, inner, shown.name, lime);
    top = Words(other + u * 8, top + u * 2, inner, shown.about) + u * 8;
    top = Pair(other + u * 8, top, inner, "Standing", Signed(value, 0), value < 0 ? danger : lime);
    Bar(other + u * 8, top, inner, u * 6, (value + 100) / 200.0, value < 0 ? danger : lime);
    top = Pair(other + u * 8, top + u * 12, inner, "They call you", Faction::Grade(shown));
    if (Faction::IsMember(shown))
    {
        top = Pair(other + u * 8, top, inner, "Rank", Faction::RankName(shown, Faction::Rank(shown)) == "" ? "Member" : Faction::RankName(shown, Faction::Rank(shown)));
    }
    if (Faction::IsHostile(shown))
    {
        top = Pair(other + u * 8, top, inner, "On sight", "They attack", danger);
    }
    if (Faction::Bounty(shown) > 0)
    {
        top = Pair(other + u * 8, top, inner, "Bounty", Faction::Bounty(shown) + " " + Trade::money.name, danger);
    }
    for (int64 rank = 1; rank <= Faction::MostRank(shown); ++rank)
    {
        if (rank == 1)
        {
            top = Head(other + u * 8, top + u * 6, inner, "Ranks");
        }
        top = Words(other + u * 8, top, inner, Faction::RankName(shown, rank), rank <= Faction::Rank(shown) ? lime : rank == Faction::Rank(shown) + 1 ? cream : faint);
    }
    if (Faction::Rank(shown) < Faction::MostRank(shown))
    {
        Words(other + u * 8, top + u * 4, inner, Faction::IsDue(shown) ? "You can be " + Faction::RankName(shown, Faction::Rank(shown) + 1) + ". Ask for it." : Faction::RankName(shown, Faction::Rank(shown) + 1) + " asks for: " + Faction::Lacking(shown) + ".", faint);
    }
}

void DrawPage(float x, float y, float width, float height)
{
    if (page == status)
    {
        DrawStatus(x, y, width, height);
    }
    else if (page == perks)
    {
        DrawPerks(x, y, width, height);
    }
    else if (page == items)
    {
        DrawItems(x, y, width, height);
    }
    else if (page == quests)
    {
        DrawQuests(x, y, width, height);
    }
    else
    {
        DrawStanding(x, y, width, height);
    }
}

string FootNote()
{
    return page == items                      ? "Carrying: " + Text::Fixed(WeightOfAll(), 1) + " kg"
         : Player::points > 0                 ? Player::points + (Player::points == 1 ? " point" : " points") + " to spend"
         : Perk::picks > 0 && Perk::count > 0 ? Perk::picks + (Perk::picks == 1 ? " perk" : " perks") + " to choose"
         :                                      World::scene.name;
}

string Mending()
{
    if (page != items || RowCount() == 0)
    {
        return "";
    }
    Content::Prototype used = Inventory::MendedWith(ItemIndex(item_at));
    return used.exists ? KeysOf("base:menu_action_five") + " REPAIR " + Percent(Inventory::mending_share) + " WITH " + used.name.upper + "   " : "";
}

string FootKeys()
{
    return KeysOf("base:menu_left", "base:menu_right") + " PAGE   " + KeysOf("base:menu_up", "base:menu_down") + " SELECT   "
         + (page == status && Player::points > 0 ? KeysOf("base:menu_select") + " SPEND A POINT   " : "")
         + (page == items ? Mending() + KeysOf("base:menu_action_three") + " FILTER   [0]-[9] BELT   " + KeysOf("base:menu_action") + " DROP   " : "")
         + KeysOf("base:menu_back") + " BACK";
}

void DrawMenu()
{
    Shell(player.name, "Level " + Player::level);
    PageNote(MoneyShown());
    ShellFoot(FootNote(), FootKeys());
    DrawPage(PageLeft(), PageTop(), PageWide(), PageTall());
    uint goes = PageTabs(page);
    if (goes != page)
    {
        Sound::Play("sound:tick");
        GoTo(goes);
    }
}

void OnSkillChanged(Content::Skill skill, int64 change, int64 value)
{
    if (!skill.hidden && skill.name != "" && !Input::menu_open)
    {
        Ui::Notify(skill.name + (change > 0 ? " is now " : " is down to ") + value);
    }
}

void OnLevelGained(int64 level)
{
    Ui::Notify("Level " + level + (Player::points > 0 || Perk::picks > 0 ? ", " + Ui::Key("base:character_sheet") + " to grow" : ""));
    Sound::Play("sound:discovered");
}

void OnPerkChanged(Content::Perk perk, bool gained)
{
    if (perk.hidden)
    {
        return;
    }
    if (perk.name != "")
    {
        Ui::Notify(perk.name + (gained ? " is yours" : " is gone"));
    }
    if (gained)
    {
        Sound::Play("sound:confirm");
    }
}

void OnCyberfallOpenPage(Object from, Object to, int64 wanted)
{
    if (!is_open)
    {
        GoTo(uint(wanted));
    }
}

void OnSceneOpened()
{
    if (is_open)
    {
        CloseMenu();
    }
}

void OnUpdate(float seconds)
{
    clock += seconds;
    lit    = 0;
    if (!is_open && Inventory::is_open && !Inventory::other.exists)
    {
        GoTo(items);
    }
    else if (is_open && ShowsPockets(page) && !Inventory::is_open)
    {
        CloseMenu();
    }
    if (is_open && player.is_down)
    {
        CloseMenu();
    }
    if (is_open && !Input::is_paused)
    {
        SettlePick();
        TurnWheel();
        DrawMenu();
    }
}
