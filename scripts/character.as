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

bool IsKnown(content::faction faction)
{
    return !faction.hidden && faction.name != "";
}

content::faction KnownFaction(uint row)
{
    foreach (auto faction : content::every_faction)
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
    return content::faction();
}

uint FactionCount()
{
    uint count = 0;
    foreach (auto faction : content::every_faction)
    {
        count += IsKnown(faction) ? 1 : 0;
    }
    return count;
}

uint RowCount()
{
    return page == status    ? attribute::count + skill::count
         : page == perks     ? perk::count
         : page == items     ? player.items.size
         : page == equipment ? GearCount()
         : page == quests    ? quest::known_count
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
    Pick(RowCount() == 0 ? 0 : uint(math::minimum(Picked(), RowCount() - 1)));
}

void GoTo(uint wanted)
{
    if (!is_open || ShowsPockets(wanted) != ShowsPockets(page))
    {
        if (ShowsPockets(wanted))
        {
            input::menu_open = false;
            inventory::open();
        }
        else
        {
            inventory::close();
            input::menu_open = true;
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
    inventory::close();
    input::menu_open = false;
    is_open          = false;
}

void OpenQuests()
{
    GoTo(quests);
    for (uint index = 0; index < quest::known_count; index++)
    {
        quest_at = quest::known(index) == quest::followed ? index : quest_at;
    }
}

void Act()
{
    if (RowCount() == 0)
    {
        return;
    }
    if (page == status && stat_at < attribute::count)
    {
        attribute::spend(attribute::listed(stat_at));
    }
    else if (page == status)
    {
        skill::spend(skill::listed(stat_at - attribute::count));
    }
    else if (page == perks)
    {
        content::perk wanted = perk::listed(perk_at);
        if (!perk::has(wanted) && !perk::take(wanted))
        {
            ui::notify(perk::meets(wanted) ? "No perk to choose yet" : "Needs " + perk::needs(wanted));
        }
    }
    else if (page == items)
    {
        inventory::use(item_at);
    }
    else if (page == equipment)
    {
        inventory::use(GearIndex(gear_at));
    }
    else if (page == quests)
    {
        content::quest wanted = quest::known(quest_at);
        if (wanted == quest::followed)
        {
            quest::follow_nothing();
        }
        else if (quest::progress_of(wanted) == quest::progress::active)
        {
            quest::follow(wanted);
        }
    }
}

void HandlePockets(content::action action)
{
    uint index = page == items ? item_at : GearIndex(gear_at);
    if (RowCount() == 0)
    {
        return;
    }
    if (action == "base:menu_action")
    {
        inventory::drop(index);
    }
    else if (action == "base:menu_action_five")
    {
        inventory::mend(index);
    }
    for (uint slot = 0; slot <= 9; slot++)
    {
        if (action == "base:quickslot" + slot)
        {
            inventory::put_on_belt(index, slot);
        }
    }
}

void on_action_pressed(content::action action)
{
    if (!is_open)
    {
        if (input::menu_open || dialogue::is_active || player.is_down)
        {
            return;
        }
        if (action == "base:character_sheet")
        {
            GoTo(perk::picks > 0 && player::points == 0 && perk::count > 0 ? perks : page);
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
        input::menu_open = false;
        page             = items;
        shown_for        = 0;
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        GoTo((page + (action == "base:menu_right" ? 1 : pages - 1)) % pages);
        sound::play("sound:tick");
    }
    else if ((action == "base:menu_up" || action == "base:menu_down") && RowCount() != 0)
    {
        Pick((Picked() + (action == "base:menu_down" ? 1 : RowCount() - 1)) % RowCount());
        sound::play("sound:tick");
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
    ui::font = "cyberfall:font_mid";
    for (uint index = 0; index < pages; index++)
    {
        float middle  = x + (index + 0.5) * cell;
        float words   = y + (height - ui::line_height) * 0.5;
        bool  pointed = input::is_over(x + index * cell, y, cell, height);
        goes = input::is_clicked(x + index * cell, y, cell, height) ? index : goes;
        if (index != page)
        {
            ui::text(middle - ui::text_width(PageName(index)) * 0.5, words, PageName(index), pointed ? pink_pale : pink_text_dim);
            continue;
        }
        GlowingCentered(middle, words, PageName(index), cactus);
        for (int side = -1; side <= 1; side += 2)
        {
            float edge = middle + side * (ui::text_width(PageName(index)) * 0.5 + u * 7);
            ui::line(edge, y + height * 0.18, edge, y + height * 0.82, 1.5, cactus);
            ui::line(edge, y + height * 0.18, edge - side * u * 2.5, y + height * 0.18, 1.5, cactus);
            ui::line(edge, y + height * 0.82, edge - side * u * 2.5, y + height * 0.82, 1.5, cactus);
        }
    }
    ui::rectangle(x, y + height + u * 2, width, 1, ui::faded(pink_text, 0.4));
    ui::rectangle(x, y + height + u * 4, width, 1, ui::faded(pink_text, 0.12));
    if (goes != page)
    {
        GoTo(goes);
        sound::play("sound:tick");
    }
}

void DrawFooter(float x, float y, float width, float height)
{
    float  u     = Unit();
    float  bar   = width * 0.22;
    double most  = player.health.most + player.health.bonus;
    double left  = math::maximum(most - player.health.lost, 0.0);
    ui::font = "cyberfall:font_page";
    float words = y + (height - ui::line_height) * 0.5;
    ui::rectangle(x, y - u * 3, width, 1, ui::faded(pink_text, 0.4));
    ui::text(x, words, "HP", pink_pale);
    NeonBar(x + u * 14, y + height * 0.5 - u * 1.5, bar, u * 3, left / most);
    ui::text(x + u * 19 + bar, words, math::round(left) + "/" + math::round(most), cactus);
    ui::text(x + bar + u * 62, words, "LVL " + player::level, pink_pale);
    NeonBar(x + bar + u * 94, y + height * 0.5 - u * 1.5, bar * 0.7, u * 3, player::level_progress);
    ui::text(x + bar * 1.7 + u * 104, words, trade::coins(player) + " " + trade::money.name.upper, pink_text_dim);
    for (uint index = 0; index < 3; index++)
    {
        Lamp(x + width - u * (8 + (2 - index) * 9), y + height * 0.5 - u * 2, u * 4, u * 4);
    }
}

string StatName(uint index)
{
    return index < attribute::count ? attribute::listed(index).name : skill::listed(index - attribute::count).name;
}

int64 StatValue(uint index)
{
    return index < attribute::count ? attribute::value(attribute::listed(index)) : skill::value(skill::listed(index - attribute::count));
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
    return "LEVEL " + player::level
         + (player::points > 0 ? "   -   " + player::points + (player::points == 1 ? " POINT" : " POINTS") + " TO SPEND" : "")
         + (perk::picks > 0 && perk::count > 0 ? "   -   " + perk::picks + (perk::picks == 1 ? " PERK" : " PERKS") + " TO CHOOSE" : "");
}

void DrawStatus(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 28) / 3;
    uint  half   = attribute::count + (skill::count + 1) / 2;
    ui::font = "cyberfall:font_big";
    Glowing(x, y, player.name.upper, cactus);
    ui::picture("sunset_seal", x + width - ui::line_height * 1.2, y, ui::line_height * 1.2, ui::line_height * 1.2);
    float top = y + ui::line_height * 1.1;
    ui::font = "cyberfall:font_page";
    ui::text(x, top, ToSpend(), purple_dim);
    top += ui::line_height * 1.8;
    DrawStats(x,                         top, column, "Attributes", 0,                attribute::count);
    DrawStats(x + column + u * 14,       top, column, "Skills",     attribute::count, half);
    DrawStats(x + (column + u * 14) * 2, top, column, " ",          half,             attribute::count + skill::count);
    if (RowCount() == 0)
    {
        return;
    }
    bool   is_skill = stat_at >= attribute::count;
    float  detail   = y + height - ui::line_height * 4;
    ui::rectangle(x, detail, width, 1, ui::faded(pink_text, 0.3));
    detail += u * 4;
    ui::font = "cyberfall:font_mid";
    Glowing(x, detail, StatName(stat_at).upper, cactus);
    NeonBar(x + width * 0.3, detail + ui::line_height * 0.5 - u * 1.5, width * 0.55, u * 3, StatValue(stat_at) / 100.0);
    TextRight(x + width, detail, "" + StatValue(stat_at), cactus);
    detail += ui::line_height * 1.2;
    detail = Note(x, detail, width, is_skill ? skill::listed(stat_at - attribute::count).about + " " + math::floor(skill::progress(skill::listed(stat_at - attribute::count)) * 100) + "% of the way to the next point." : attribute::listed(stat_at).about);
    if (player::points > 0)
    {
        ui::help(x, detail + u * 2, KeysOf("base:menu_select") + " SPEND A POINT", pink_text, cactus);
    }
}

void DrawPerks(float x, float y, float width, float height)
{
    float u      = Unit();
    float column = (width - u * 14) * 0.5;
    float other  = x + column + u * 14;
    float top    = Heading(x, y, column, perk::picks > 0 ? "Perks   " + perk::picks + " to choose" : "Perks");
    uint  fits   = FittingRows(y + height - top);
    uint  first  = FirstRow(top_row, perk_at, perk::count, fits);
    top_row = first;
    if (perk::count == 0)
    {
        Note(x, top, column, "None yet.");
        return;
    }
    for (uint index = first; index < perk::count && index < first + fits; index++)
    {
        content::perk shown = perk::listed(index);
        if (ListRow(x, top, column, shown.name.upper, perk::has(shown) ? "YOURS" : "", index == perk_at, perk::has(shown) ? cactus : perk::meets(shown) ? pink_pale : pink_text_dim))
        {
            perk_at = index;
        }
        top += RowHeight();
    }
    content::perk shown = perk::listed(perk_at);
    top = Heading(other, y, column, shown.name);
    top = Stat(other, top, column, "Needs", perk::needs(shown) == "" ? "Nothing" : perk::needs(shown), perk::meets(shown) ? cactus : pink);
    top = Note(other, top + u * 4, column, shown.about) + u * 8;
    if (perk::has(shown) || perk::can_take(shown))
    {
        ui::help(other, top, perk::has(shown) ? "THIS ONE IS YOURS" : KeysOf("base:menu_select") + " CHOOSE THIS ONE", perk::has(shown) ? cactus : pink_text, cactus);
    }
}

string BeltMark(content::prototype kind)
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

string KindOf(content::prototype kind)
{
    return kind.weapon.exists ? "Weapon" : kind.garment.exists ? "Clothing" : kind.remedy.exists ? "Medical" : kind == trade::money ? "Money" : "Goods";
}

double WeightOfAll()
{
    double sum = 0;
    foreach (item_stack stack : player.items)
    {
        sum += stack.prototype.item.weight * stack.count;
    }
    return sum;
}

string Percent(double share)
{
    return "" + math::round(share * 100) + "%";
}

float DrawItem(float x, float y, float width, uint index)
{
    item_stack         stack = player.items[index];
    content::prototype kind  = stack.prototype;
    y = Heading(x, y, width, kind.name);
    y = Stat(x, y, width, "Type", KindOf(kind));
    y = Stat(x, y, width, "Value", "" + kind.item.value + " " + trade::money.name);
    y = Stat(x, y, width, "Weight", text::fixed(kind.item.weight, 1) + " kg");
    if (kind.remedy.exists)
    {
        y = Stat(x, y, width, "Restores", math::round(kind.remedy.heals) + " HP");
    }
    if (stack.stolen)
    {
        y = Stat(x, y, width, "Stolen from", stack.owner.exists ? stack.owner.name : "Somebody", pink);
    }
    if (kind.weapon.exists)
    {
        content::handling handling = kind.weapon.handling;
        int64             loaded   = handling.magazine - (stack.thing.exists ? stack.thing.weapon.spent : 0);
        y = Stat(x, y, width, "Damage", "" + math::round(kind.weapon.damage) + (handling.pellets > 1 ? " x " + handling.pellets : ""));
        y = Stat(x, y, width, "Skill", handling.skill.exists ? handling.skill.name : "None");
        if (handling.magazine > 0)
        {
            y = Stat(x, y, width, "Magazine", loaded + " / " + handling.magazine);
            NeonBar(x, y, width, Unit() * 3, double(loaded) / handling.magazine);
            y = Stat(x, y + Unit() * 7, width, "Reserve", "" + player.items.count(kind.weapon.ammunition));
        }
        y = Stat(x, y, width, "Condition", Percent(1 - stack.wear), stack.wear > content::repair_rules("base:repairs").worn_from ? pink : cactus);
        y = Stat(x, y, width, "Range", text::fixed(handling.reach, handling.reach < 10 ? 1 : 0) + " m");
    }
    return y + Unit() * 8;
}

string MendingWords(uint index)
{
    content::prototype used = inventory::mended_with(index);
    return used.exists ? KeysOf("base:menu_action_five") + " REPAIR " + Percent(inventory::mending_share) + " WITH " + used.name.upper : "";
}

string UseWords(content::prototype kind, bool is_on)
{
    return kind.weapon.exists ? (is_on ? "IN HAND" : KeysOf("base:menu_select") + " DRAW THIS ONE") : kind.garment.exists ? KeysOf("base:menu_select") + (is_on ? " TAKE OFF" : " PUT ON") : KeysOf("base:menu_select") + " USE";
}

bool IsInUse(uint index)
{
    return player.items[index].prototype.garment.exists ? inventory::is_worn(index) : player.items[index].prototype.weapon.exists && player.held.exists && player.held.name == player.items[index].prototype.name;
}

string ItemWords(uint index)
{
    return player.items[index].prototype.name.upper + BeltMark(player.items[index].prototype) + (player.items[index].stolen ? " (STOLEN)" : "");
}

float HelpLine(float x, float y, float width, string words)
{
    ui::help(x, y, Fitted(words, width), pink_text, cactus);
    return words == "" ? y : y + ui::line_height * 1.2;
}

void DrawItemHelp(float x, float y, float width, uint index)
{
    ui::font = "cyberfall:font_page";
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
    float below  = y + height - ui::line_height * 3;
    uint  fits   = FittingRows(below - top - u * 4);
    uint  first  = FirstRow(top_row, item_at, player.items.size, fits);
    top_row = first;
    Stat(x, below, column, trade::money.name, "" + trade::coins(player));
    Stat(x, below + ui::line_height * 1.35, column, "Weight", text::fixed(WeightOfAll(), 1) + " kg");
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
    for (uint slot = 0; slot < inventory::slots; slot++)
    {
        if (inventory::worn(slot).exists && inventory::worn(slot).garment.picture != "")
        {
            return true;
        }
    }
    return false;
}

void DrawPictures(bool bodies, float x, float y, float tall)
{
    for (uint slot = 0; slot < inventory::slots; slot++)
    {
        object garment = inventory::worn(slot);
        if (garment.exists && garment.garment.picture != "" && garment.garment.body.exists == bodies && !inventory::is_covered(slot))
        {
            ui::picture(garment.garment.picture, x, y, tall * 0.5, tall);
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
        float tall = math::minimum(height, middle * 2);
        DrawPictures(true,  x + column + gap + (middle - tall * 0.5) * 0.5, y + (height - tall) * 0.5, tall);
        DrawPictures(false, x + column + gap + (middle - tall * 0.5) * 0.5, y + (height - tall) * 0.5, tall);
        ui::font = "cyberfall:font_page";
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

void DrawBox(float x, float y, float size, quest::progress progress)
{
    uint colour = progress == quest::progress::active ? cactus : progress == quest::progress::failed ? pink : cactus_dim;
    FlatPanel(x, y, size, size, 0x00000060, colour, 1.5);
    if (progress == quest::progress::succeeded)
    {
        ui::line(x + size * 0.2, y + size * 0.5, x + size * 0.42, y + size * 0.75, 1.8, colour);
        ui::line(x + size * 0.42, y + size * 0.75, x + size * 0.82, y + size * 0.25, 1.8, colour);
    }
    else if (progress == quest::progress::failed)
    {
        ui::line(x + size * 0.25, y + size * 0.25, x + size * 0.75, y + size * 0.75, 1.8, colour);
        ui::line(x + size * 0.75, y + size * 0.25, x + size * 0.25, y + size * 0.75, 1.8, colour);
    }
}

string GroupWords(content::group group)
{
    return group.name.upper + (quest::needed_in(group) == 0 ? "" : "   " + quest::done_in(group) + " OF " + quest::needed_in(group));
}

void DrawObjectives(content::quest quest, float x, float y, float width, float bottom)
{
    float          size = ui::line_height * 0.6;
    content::group last;
    for (uint index = 0; index < quest::objective_count(quest); index++)
    {
        content::objective objective = quest::objective(quest, index);
        quest::progress    progress  = quest::progress_of(objective);
        content::group     group     = quest::heading(objective);
        string             words     = quest::words(objective) + (objective.optional ? " (optional)" : "");
        float              indent    = size + Unit() * 5;
        if (progress == quest::progress::unstarted || quest::words(objective) == "")
        {
            continue;
        }
        if (y + ui::line_height + ui::wrapped_height(width - indent, words) > bottom)
        {
            return;
        }
        if (group.exists && group != last && group.name != "")
        {
            ui::text(x, y, GroupWords(group), purple);
            y += ui::line_height * 1.3;
        }
        last = group;
        DrawBox(x, y + (ui::line_height - size) * 0.5, size, progress);
        y += ui::wrapped(x + indent, y, width - indent, words, progress == quest::progress::active ? cactus : cactus_dim) + Unit() * 2.5;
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
    uint  first  = FirstRow(top_row, quest_at, quest::known_count, fits);
    top_row = first;
    if (quest::known_count == 0)
    {
        Note(x, top, column, "NO QUESTS YET.\n\nAsk around. People in the districts know things.");
        return;
    }
    for (uint index = first; index < quest::known_count && index < first + fits; index++)
    {
        content::quest  shown    = quest::known(index);
        quest::progress progress = quest::progress_of(shown);
        if (ListRow(x, top, column, quest::title(shown).upper, shown == quest::followed ? "FOLLOWED" : progress == quest::progress::succeeded ? "DONE" : progress == quest::progress::failed ? "FAILED" : "", index == quest_at, progress == quest::progress::active ? pink_pale : pink_text_dim))
        {
            quest_at = index;
        }
        top += RowHeight();
    }
    content::quest shown = quest::known(quest_at);
    top = Heading(other, y, wide, quest::title(shown));
    if (quest::story(shown) != "")
    {
        top = Note(other, top, wide, quest::story(shown)) + u * 6;
    }
    float below = y + height - ui::line_height;
    DrawObjectives(shown, other, top, wide, below - u * 4);
    if (quest::progress_of(shown) == quest::progress::active)
    {
        ui::help(other, below, KeysOf("base:menu_select") + (shown == quest::followed ? " HIDE FROM COMPASS AND MAP" : " SHOW ON COMPASS AND MAP"), pink_text, cactus);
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
        content::faction shown = KnownFaction(index);
        if (ListRow(x, top, column, shown.name.upper, faction::grade(shown).upper, index == faction_at, faction::is_hostile(shown) ? pink : pink_pale))
        {
            faction_at = index;
        }
        top += RowHeight();
    }
    content::faction shown = KnownFaction(faction_at);
    int64            value = faction::standing(shown);
    top = Heading(other, y, column, shown.name);
    top = Stat(other, top, column, "Standing", (value > 0 ? "+" : "") + value, value < 0 ? pink : cactus);
    NeonBar(other, top, column, u * 3, (value + 100) / 200.0);
    top = Stat(other, top + u * 7, column, "They call you", faction::grade(shown));
    if (faction::is_member(shown))
    {
        top = Stat(other, top, column, "Member", "Yes");
    }
    if (faction::is_hostile(shown))
    {
        top = Stat(other, top, column, "On sight", "They attack", pink);
    }
    if (faction::bounty(shown) > 0)
    {
        top = Stat(other, top, column, "Bounty", faction::bounty(shown) + " " + trade::money.name, pink);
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
        ui::rectangle(x, y + height * shown_for * 3.5, width, 2, ui::faded(cactus, 0.5 * (1 - shown_for * 3.5)));
    }
}

void DrawMenu()
{
    float u      = Unit();
    float width  = math::minimum(ui::width * 0.88, ui::height * 1.75);
    float height = ui::height * 0.84;
    float x      = (ui::width - width) * 0.5;
    float y      = (ui::height - height) * 0.5;
    float inner  = u * 17;
    Veil(0.7);
    Panel(x, y, width, height, u * 7);
    ui::font = "cyberfall:font_page";
    float foot = ui::line_height * 1.8;
    ui::font = "cyberfall:font_mid";
    float tabs = ui::line_height * 1.8;
    DrawTabs(x + inner, y + inner, width - inner * 2, tabs);
    DrawFooter(x + inner, y + height - inner - foot, width - inner * 2, foot);
    DrawPage(x + inner, y + inner + tabs + u * 12, width - inner * 2, height - inner * 2 - tabs - foot - u * 21);
}

void on_skill_changed(content::skill skill, int64 change, int64 value)
{
    if (!skill.hidden && skill.name != "" && !input::menu_open)
    {
        ui::notify(skill.name + (change > 0 ? " is now " : " is down to ") + value);
    }
}

void on_level_gained(int64 level)
{
    ui::notify("Level " + level + (player::points > 0 || perk::picks > 0 ? ", " + ui::key("base:character_sheet") + " to grow" : ""));
    sound::play("sound:discovered");
}

void on_perk_changed(content::perk perk, bool gained)
{
    if (perk.hidden)
    {
        return;
    }
    if (perk.name != "")
    {
        ui::notify(perk.name + (gained ? " is yours" : " is gone"));
    }
    if (gained)
    {
        sound::play("sound:confirm");
    }
}

void on_scene_opened()
{
    if (is_open)
    {
        CloseMenu();
    }
}

void on_update(float seconds)
{
    clock += seconds;
    lit    = 0;
    if (!is_open && inventory::is_open && !inventory::other.exists)
    {
        GoTo(items);
    }
    else if (is_open && ShowsPockets(page) && !inventory::is_open)
    {
        CloseMenu();
    }
    if (is_open && player.is_down)
    {
        CloseMenu();
    }
    if (is_open && !input::is_paused)
    {
        shown_for += seconds;
        SettlePick();
        TurnWheel();
        DrawMenu();
    }
}
