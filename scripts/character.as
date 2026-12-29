#include "salvage.as"

const uint status    = 0;
const uint perks     = 1;
const uint items     = 2;
const uint equipment = 3;
const uint quests    = 4;
const uint standing  = 5;
const uint pages     = 6;

bool  is_open     = false;
uint  page        = 0;
float shown_for   = 0;
uint  stat_at     = 0;
uint  perk_at     = 0;
uint  item_at     = 0;
uint  gear_at     = 0;
uint  quest_at    = 0;
uint  faction_at  = 0;
uint  top_row     = 0;

string PageName(uint index)
{
    return index == status ? "STATUS" : index == perks ? "PERKS" : index == items ? "ITEMS" : index == equipment ? "EQUIPMENT" : index == quests ? "QUESTS" : "STANDING";
}

bool ShowsPockets(uint index)
{
    return index == items || index == equipment;
}

bool IsGear(uint index)
{
    return player.items[index].prototype.weapon.exists || player.items[index].prototype.garment.exists;
}

uint GearCount()
{
    uint count = 0;
    for (uint index = 0; index < player.items.size; index++)
    {
        count += IsGear(index) ? 1 : 0;
    }
    return count;
}

uint GearIndex(uint row)
{
    for (int turn = 0; turn < 2; turn++)
    {
        for (uint index = 0; index < player.items.size; index++)
        {
            if (IsGear(index) && player.items[index].prototype.weapon.exists == (turn == 0))
            {
                if (row == 0)
                {
                    return index;
                }
                row--;
            }
        }
    }
    return 0;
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
    return page == status    ? Attribute::count + Skill::count
         : page == perks     ? Perk::count
         : page == items     ? player.items.size
         : page == equipment ? GearCount()
         : page == quests    ? Quest::known_count
         :                     FactionCount();
}

uint Picked()
{
    return page == status ? stat_at : page == perks ? perk_at : page == items ? item_at : page == equipment ? gear_at : page == quests ? quest_at : faction_at;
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
    else if (page == equipment)
    {
        gear_at = row;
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
    shown_for = !is_open || wanted != page ? 0 : shown_for;
    top_row   = !is_open || wanted != page ? 0 : top_row;
    is_open   = true;
    page      = wanted;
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
        quest_at = Quest::Known(index) == Quest::followed ? index : quest_at;
    }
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
        Inventory::Use(item_at);
    }
    else if (page == equipment)
    {
        Inventory::Use(GearIndex(gear_at));
    }
    else if (page == quests)
    {
        Content::Quest wanted = Quest::Known(quest_at);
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
    uint index = page == items ? item_at : GearIndex(gear_at);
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
        shown_for        = 0;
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

void DrawTabs(float x, float y, float width, float height)
{
    float cell = width / pages;
    float u    = Unit();
    uint  goes = page;
    Ui::font = "cyberfall:font_mid";
    for (uint index = 0; index < pages; index++)
    {
        float middle  = x + (index + 0.5) * cell;
        float words   = y + (height - Ui::line_height) * 0.5;
        bool  pointed = Input::IsOver(x + index * cell, y, cell, height);
        goes = Input::IsClicked(x + index * cell, y, cell, height) ? index : goes;
        if (index != page)
        {
            Ui::Text(middle - Ui::TextWidth(PageName(index)) * 0.5, words, PageName(index), pointed ? pink_pale : pink_text_dim);
            continue;
        }
        GlowingCentered(middle, words, PageName(index), cactus);
        for (int side = -1; side <= 1; side += 2)
        {
            float edge = middle + side * (Ui::TextWidth(PageName(index)) * 0.5 + u * 7);
            Ui::Line(edge, y + height * 0.18, edge, y + height * 0.82, 1.5, cactus);
            Ui::Line(edge, y + height * 0.18, edge - side * u * 2.5, y + height * 0.18, 1.5, cactus);
            Ui::Line(edge, y + height * 0.82, edge - side * u * 2.5, y + height * 0.82, 1.5, cactus);
        }
    }
    Ui::Rectangle(x, y + height + u * 2, width, 1, Ui::Faded(pink_text, 0.4));
    Ui::Rectangle(x, y + height + u * 4, width, 1, Ui::Faded(pink_text, 0.12));
    if (goes != page)
    {
        GoTo(goes);
        Sound::Play("sound:tick");
    }
}

void DrawFooter(float x, float y, float width, float height)
{
    float  u     = Unit();
    float  bar   = width * 0.22;
    double most  = player.health.most + player.health.bonus;
    double left  = Math::Maximum(most - player.health.lost, 0.0);
    Ui::font = "cyberfall:font_page";
    float words = y + (height - Ui::line_height) * 0.5;
    Ui::Rectangle(x, y - u * 3, width, 1, Ui::Faded(pink_text, 0.4));
    Ui::Text(x, words, "HP", pink_pale);
    NeonBar(x + u * 14, y + height * 0.5 - u * 1.5, bar, u * 3, left / most);
    Ui::Text(x + u * 19 + bar, words, Math::Round(left) + "/" + Math::Round(most), cactus);
    Ui::Text(x + bar + u * 62, words, "LVL " + Player::level, pink_pale);
    NeonBar(x + bar + u * 94, y + height * 0.5 - u * 1.5, bar * 0.7, u * 3, Player::level_progress);
    Ui::Text(x + bar * 1.7 + u * 104, words, Trade::Coins(player) + " " + Trade::money.name.upper, pink_text_dim);
    for (uint index = 0; index < 3; index++)
    {
        Lamp(x + width - u * (8 + (2 - index) * 9), y + height * 0.5 - u * 2, u * 4, u * 4);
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

void DrawStats(float x, float y, float width, string title, uint from, uint until)
{
    y = Heading(x, y, width, title);
    for (uint index = from; index < until; index++)
    {
        if (ListRow(x, y, width, StatName(index).upper, "" + StatValue(index), index == stat_at))
        {
            stat_at = index;
        }
        y += RowHeight();
    }
}

string ToSpend()
{
    return "LEVEL " + Player::level
         + (Player::points > 0 ? "   -   " + Player::points + (Player::points == 1 ? " POINT" : " POINTS") + " TO SPEND" : "")
         + (Perk::picks > 0 && Perk::count > 0 ? "   -   " + Perk::picks + (Perk::picks == 1 ? " PERK" : " PERKS") + " TO CHOOSE" : "");
}

void DrawStatus(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 28) / 3;
    uint  half   = Attribute::count + (Skill::count + 1) / 2;
    Ui::font = "cyberfall:font_big";
    Glowing(x, y, player.name.upper, cactus);
    Ui::Picture("sunset_seal", x + width - Ui::line_height * 1.2, y, Ui::line_height * 1.2, Ui::line_height * 1.2);
    float top = y + Ui::line_height * 1.1;
    Ui::font = "cyberfall:font_page";
    Ui::Text(x, top, ToSpend(), purple_dim);
    top += Ui::line_height * 1.8;
    DrawStats(x,                         top, column, "Attributes", 0,                Attribute::count);
    DrawStats(x + column + u * 14,       top, column, "Skills",     Attribute::count, half);
    DrawStats(x + (column + u * 14) * 2, top, column, " ",          half,             Attribute::count + Skill::count);
    if (RowCount() == 0)
    {
        return;
    }
    bool   is_skill = stat_at >= Attribute::count;
    float  detail   = y + height - Ui::line_height * 4;
    Ui::Rectangle(x, detail, width, 1, Ui::Faded(pink_text, 0.3));
    detail += u * 4;
    Ui::font = "cyberfall:font_mid";
    Glowing(x, detail, StatName(stat_at).upper, cactus);
    NeonBar(x + width * 0.3, detail + Ui::line_height * 0.5 - u * 1.5, width * 0.55, u * 3, StatValue(stat_at) / 100.0);
    TextRight(x + width, detail, "" + StatValue(stat_at), cactus);
    detail += Ui::line_height * 1.2;
    detail = Note(x, detail, width, is_skill ? Skill::Listed(stat_at - Attribute::count).about + " " + Math::Floor(Skill::Progress(Skill::Listed(stat_at - Attribute::count)) * 100) + "% of the way to the next point." : Attribute::Listed(stat_at).about);
    if (Player::points > 0)
    {
        Ui::Help(x, detail + u * 2, KeysOf("base:menu_select") + " SPEND A POINT", pink_text, cactus);
    }
}

void DrawPerks(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 14) * 0.5;
    float other  = x + column + u * 14;
    float top    = Heading(x, y, column, Perk::picks > 0 ? "Perks   " + Perk::picks + " to choose" : "Perks");
    uint  fits   = FittingRows(y + height - top);
    uint  first  = FirstRow(top_row, perk_at, Perk::count, fits);
    top_row = first;
    if (Perk::count == 0)
    {
        Note(x, top, column, "None yet.");
        return;
    }
    for (uint index = first; index < Perk::count && index < first + fits; index++)
    {
        Content::Perk shown = Perk::Listed(index);
        if (ListRow(x, top, column, shown.name.upper, Perk::Has(shown) ? "YOURS" : "", index == perk_at, Perk::Has(shown) ? cactus : Perk::Meets(shown) ? pink_pale : pink_text_dim))
        {
            perk_at = index;
        }
        top += RowHeight();
    }
    Content::Perk shown = Perk::Listed(perk_at);
    top = Heading(other, y, column, shown.name);
    top = Stat(other, top, column, "Needs", Perk::Needs(shown) == "" ? "Nothing" : Perk::Needs(shown), Perk::Meets(shown) ? cactus : pink);
    top = Note(other, top + u * 4, column, shown.about) + u * 8;
    if (Perk::Has(shown) || Perk::CanTake(shown))
    {
        Ui::Help(other, top, Perk::Has(shown) ? "THIS ONE IS YOURS" : KeysOf("base:menu_select") + " CHOOSE THIS ONE", Perk::Has(shown) ? cactus : pink_text, cactus);
    }
}

string BeltMark(Content::Prototype kind)
{
    for (uint slot = 0; slot <= 9; slot++)
    {
        if (player.belt.slot[slot] == kind)
        {
            return " [" + slot + "]";
        }
    }
    return "";
}

string KindOf(Content::Prototype kind)
{
    return kind.weapon.exists ? "Weapon" : kind.garment.exists ? "Clothing" : kind.remedy.exists ? "Medical" : kind == Trade::money ? "Money" : "Goods";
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

float DrawItem(float x, float y, float width, uint index)
{
    ItemStack          stack = player.items[index];
    Content::Prototype kind  = stack.prototype;
    y = Heading(x, y, width, kind.name);
    y = Stat(x, y, width, "Type", KindOf(kind));
    y = Stat(x, y, width, "Value", "" + kind.item.value + " " + Trade::money.name);
    y = Stat(x, y, width, "Weight", Text::Fixed(kind.item.weight, 1) + " kg");
    if (kind.remedy.exists)
    {
        y = Stat(x, y, width, "Restores", Math::Round(kind.remedy.heals) + " HP");
    }
    if (stack.stolen)
    {
        y = Stat(x, y, width, "Stolen from", stack.owner.exists ? stack.owner.name : "Somebody", pink);
    }
    if (kind.weapon.exists)
    {
        Content::Handling handling = kind.weapon.handling;
        int64             loaded   = handling.magazine - (stack.thing.exists ? stack.thing.weapon.spent : 0);
        y = Stat(x, y, width, "Damage", "" + Math::Round(kind.weapon.damage) + (handling.pellets > 1 ? " x " + handling.pellets : ""));
        y = Stat(x, y, width, "Skill", handling.skill.exists ? handling.skill.name : "None");
        if (handling.magazine > 0)
        {
            y = Stat(x, y, width, "Magazine", loaded + " / " + handling.magazine);
            NeonBar(x, y, width, Unit() * 3, double(loaded) / handling.magazine);
            y = Stat(x, y + Unit() * 7, width, "Reserve", "" + player.items.Count(kind.weapon.ammunition));
        }
        y = Stat(x, y, width, "Condition", Percent(1 - stack.wear), stack.wear > Content::RepairRules("base:repairs").worn_from ? pink : cactus);
        y = Stat(x, y, width, "Range", Text::Fixed(handling.reach, handling.reach < 10 ? 1 : 0) + " m");
    }
    return y + Unit() * 8;
}

string MendingWords(uint index)
{
    Content::Prototype used = Inventory::MendedWith(index);
    return used.exists ? KeysOf("base:menu_action_five") + " REPAIR " + Percent(Inventory::mending_share) + " WITH " + used.name.upper : "";
}

string UseWords(Content::Prototype kind, bool is_on)
{
    return kind.weapon.exists ? (is_on ? "IN HAND" : KeysOf("base:menu_select") + " DRAW THIS ONE") : kind.garment.exists ? KeysOf("base:menu_select") + (is_on ? " TAKE OFF" : " PUT ON") : KeysOf("base:menu_select") + " USE";
}

bool IsInUse(uint index)
{
    return player.items[index].prototype.garment.exists ? Inventory::IsWorn(index) : player.items[index].prototype.weapon.exists && player.held.exists && player.held.name == player.items[index].prototype.name;
}

string ItemWords(uint index)
{
    return player.items[index].prototype.name.upper + BeltMark(player.items[index].prototype) + (player.items[index].stolen ? " (STOLEN)" : "");
}

float HelpLine(float x, float y, float width, string words)
{
    Ui::Help(x, y, Fitted(words, width), pink_text, cactus);
    return words == "" ? y : y + Ui::line_height * 1.2;
}

void DrawItemHelp(float x, float y, float width, uint index)
{
    Ui::font = "cyberfall:font_page";
    y = HelpLine(x, y, width, UseWords(player.items[index].prototype, IsInUse(index)));
    y = HelpLine(x, y, width, MendingWords(index));
    y = HelpLine(x, y, width, KeysOf("base:menu_action") + " DROP");
    HelpLine(x, y, width, "[0]-[9] PUT ON THE BELT");
}

void DrawItems(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 14) * 0.5;
    float other  = x + column + u * 14;
    float top    = Heading(x, y, column, "Carried");
    float below  = y + height - Ui::line_height * 3;
    uint  fits   = FittingRows(below - top - u * 4);
    uint  first  = FirstRow(top_row, item_at, player.items.size, fits);
    top_row = first;
    Stat(x, below, column, Trade::money.name, "" + Trade::Coins(player));
    Stat(x, below + Ui::line_height * 1.35, column, "Weight", Text::Fixed(WeightOfAll(), 1) + " kg");
    if (player.items.size == 0)
    {
        Note(x, top, column, "NOTHING BUT THE CLOTHES ON YOUR BACK.");
        return;
    }
    for (uint index = first; index < player.items.size && index < first + fits; index++)
    {
        if (ListRow(x, top, column, ItemWords(index), player.items[index].count > 1 ? "x" + player.items[index].count : IsInUse(index) ? "IN USE" : "", index == item_at))
        {
            item_at = index;
        }
        top += RowHeight();
    }
    DrawItemHelp(other, DrawItem(other, y, column, item_at), column, item_at);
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
            Ui::Picture(garment.garment.picture, x, y, tall * 0.5, tall);
        }
    }
}

void DrawEquipment(float x, float y, float width, float height)
{
    float u      = Unit();
    bool  figure = ShowsClothes();
    float gap    = u * 14;
    float column = figure ? (width - gap * 2) * 0.36 : (width - gap) * 0.5;
    float middle = width - column * 2 - gap * 2;
    float other  = x + width - column;
    float top    = Heading(x, y, column, "Weapons and clothes");
    uint  count  = GearCount();
    uint  fits   = FittingRows(y + height - top);
    uint  first  = FirstRow(top_row, gear_at, count, fits);
    top_row = first;
    if (figure)
    {
        float tall = Math::Minimum(height, middle * 2);
        DrawPictures(true,  x + column + gap + (middle - tall * 0.5) * 0.5, y + (height - tall) * 0.5, tall);
        DrawPictures(false, x + column + gap + (middle - tall * 0.5) * 0.5, y + (height - tall) * 0.5, tall);
        Ui::font = "cyberfall:font_page";
    }
    if (count == 0)
    {
        Note(x, top, column, "NOTHING TO DRAW OR WEAR.");
        return;
    }
    for (uint index = first; index < count && index < first + fits; index++)
    {
        uint place = GearIndex(index);
        if (ListRow(x, top, column, ItemWords(place), IsInUse(place) ? (player.items[place].prototype.weapon.exists ? "IN HAND" : "WORN") : "", index == gear_at))
        {
            gear_at = index;
        }
        top += RowHeight();
    }
    DrawItemHelp(other, DrawItem(other, y, column, GearIndex(gear_at)), column, GearIndex(gear_at));
}

void DrawBox(float x, float y, float size, Quest::Progress progress)
{
    uint colour = progress == Quest::Progress::active ? cactus : progress == Quest::Progress::failed ? pink : cactus_dim;
    FlatPanel(x, y, size, size, 0x00000060, colour, 1.5);
    if (progress == Quest::Progress::succeeded)
    {
        Ui::Line(x + size * 0.2, y + size * 0.5, x + size * 0.42, y + size * 0.75, 1.8, colour);
        Ui::Line(x + size * 0.42, y + size * 0.75, x + size * 0.82, y + size * 0.25, 1.8, colour);
    }
    else if (progress == Quest::Progress::failed)
    {
        Ui::Line(x + size * 0.25, y + size * 0.25, x + size * 0.75, y + size * 0.75, 1.8, colour);
        Ui::Line(x + size * 0.75, y + size * 0.25, x + size * 0.25, y + size * 0.75, 1.8, colour);
    }
}

string GroupWords(Content::Group group)
{
    return group.name.upper + (Quest::NeededIn(group) == 0 ? "" : "   " + Quest::DoneIn(group) + " OF " + Quest::NeededIn(group));
}

void DrawObjectives(Content::Quest quest, float x, float y, float width, float bottom)
{
    float          size = Ui::line_height * 0.6;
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
            Ui::Text(x, y, GroupWords(group), purple);
            y += Ui::line_height * 1.3;
        }
        last = group;
        DrawBox(x, y + (Ui::line_height - size) * 0.5, size, progress);
        y += Ui::Wrapped(x + indent, y, width - indent, words, progress == Quest::Progress::active ? cactus : cactus_dim) + Unit() * 2.5;
    }
}

void DrawQuests(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 14) * 0.42;
    float other  = x + column + u * 14;
    float wide   = width - column - u * 14;
    float top    = Heading(x, y, column, "Quests");
    uint  fits   = FittingRows(y + height - top);
    uint  first  = FirstRow(top_row, quest_at, Quest::known_count, fits);
    top_row = first;
    if (Quest::known_count == 0)
    {
        Note(x, top, column, "NO QUESTS YET.\n\nAsk around. People in the districts know things.");
        return;
    }
    for (uint index = first; index < Quest::known_count && index < first + fits; index++)
    {
        Content::Quest  shown    = Quest::Known(index);
        Quest::Progress progress = Quest::ProgressOf(shown);
        if (ListRow(x, top, column, Quest::Title(shown).upper, shown == Quest::followed ? "FOLLOWED" : progress == Quest::Progress::succeeded ? "DONE" : progress == Quest::Progress::failed ? "FAILED" : "", index == quest_at, progress == Quest::Progress::active ? pink_pale : pink_text_dim))
        {
            quest_at = index;
        }
        top += RowHeight();
    }
    Content::Quest shown = Quest::Known(quest_at);
    top = Heading(other, y, wide, Quest::Title(shown));
    if (Quest::Story(shown) != "")
    {
        top = Note(other, top, wide, Quest::Story(shown)) + u * 6;
    }
    float below = y + height - Ui::line_height;
    DrawObjectives(shown, other, top, wide, below - u * 4);
    if (Quest::ProgressOf(shown) == Quest::Progress::active)
    {
        Ui::Help(other, below, KeysOf("base:menu_select") + (shown == Quest::followed ? " HIDE FROM COMPASS AND MAP" : " SHOW ON COMPASS AND MAP"), pink_text, cactus);
    }
}

void DrawStanding(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 14) * 0.5;
    float other  = x + column + u * 14;
    float top    = Heading(x, y, column, "Who you stand with");
    uint  count  = FactionCount();
    uint  fits   = FittingRows(y + height - top);
    uint  first  = FirstRow(top_row, faction_at, count, fits);
    top_row = first;
    if (count == 0)
    {
        Note(x, top, column, "NOBODY KNOWS YOUR NAME YET.");
        return;
    }
    for (uint index = first; index < count && index < first + fits; index++)
    {
        Content::Faction shown = KnownFaction(index);
        if (ListRow(x, top, column, shown.name.upper, Faction::Grade(shown).upper, index == faction_at, Faction::IsHostile(shown) ? pink : pink_pale))
        {
            faction_at = index;
        }
        top += RowHeight();
    }
    Content::Faction shown = KnownFaction(faction_at);
    int64            value = Faction::Standing(shown);
    top = Heading(other, y, column, shown.name);
    top = Stat(other, top, column, "Standing", (value > 0 ? "+" : "") + value, value < 0 ? pink : cactus);
    NeonBar(other, top, column, u * 3, (value + 100) / 200.0);
    top = Stat(other, top + u * 7, column, "They call you", Faction::Grade(shown));
    if (Faction::IsMember(shown))
    {
        top = Stat(other, top, column, "Member", "Yes");
    }
    if (Faction::IsHostile(shown))
    {
        top = Stat(other, top, column, "On sight", "They attack", pink);
    }
    if (Faction::Bounty(shown) > 0)
    {
        top = Stat(other, top, column, "Bounty", Faction::Bounty(shown) + " " + Trade::money.name, pink);
    }
    Note(other, top + u * 4, column, shown.about);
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
    else if (page == equipment)
    {
        DrawEquipment(x, y, width, height);
    }
    else if (page == quests)
    {
        DrawQuests(x, y, width, height);
    }
    else
    {
        DrawStanding(x, y, width, height);
    }
    if (shown_for * 3.5 < 1)
    {
        Ui::Rectangle(x, y + height * shown_for * 3.5, width, 2, Ui::Faded(cactus, 0.5 * (1 - shown_for * 3.5)));
    }
}

void DrawMenu()
{
    float u      = Unit();
    float width  = Math::Minimum(Ui::width * 0.88, Ui::height * 1.75);
    float height = Ui::height * 0.84;
    float x      = (Ui::width - width) * 0.5;
    float y      = (Ui::height - height) * 0.5;
    float inner  = u * 17;
    Veil(0.7);
    Panel(x, y, width, height, u * 7);
    Ui::font = "cyberfall:font_page";
    float foot = Ui::line_height * 1.8;
    Ui::font = "cyberfall:font_mid";
    float tabs = Ui::line_height * 1.8;
    DrawTabs(x + inner, y + inner, width - inner * 2, tabs);
    DrawFooter(x + inner, y + height - inner - foot, width - inner * 2, foot);
    DrawPage(x + inner, y + inner + tabs + u * 12, width - inner * 2, height - inner * 2 - tabs - foot - u * 21);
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
        shown_for += seconds;
        SettlePick();
        TurnWheel();
        DrawMenu();
    }
}
