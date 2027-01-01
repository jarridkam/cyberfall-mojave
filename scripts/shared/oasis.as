#include "salvage.as"

const uint espresso     = 0x0d0a09f5;
const uint espresso_low = 0x120d0af5;
const uint copper       = 0xd78e54ff;
const uint copper_dark  = 0x623a22ff;
const uint copper_muted = 0x84583cff;
const uint lime         = 0x71f184ff;
const uint rose         = 0xeb6dbcff;
const uint cyan         = 0x31cfebff;
const uint cyan_deep    = 0x0a2733f5;
const uint amber        = 0xebb96eff;
const uint cream        = 0xe8deccff;
const uint faint        = 0x918474ff;
const uint danger       = 0xea4b4cff;
const uint switched_off = 0x625951ff;
const uint violet       = 0xad7be6ff;

float Hair()
{
    return Math::Maximum(1, Unit() * 0.5);
}

void Frame(float x, float y, float width, float height)
{
    float u = Unit();
    Ui::Cut(x, y, width, height, u * 5, espresso);
    Ui::Outline(x, y, width, height, u * 5, u * 1.3, copper_dark);
    Ui::Outline(x + u * 0.5, y + u * 0.5, width - u, height - u, u * 4.8, Hair() * 1.3, copper);
    Ui::Outline(x + u * 2, y + u * 2, width - u * 4, height - u * 4, u * 4.2, 1, Ui::Faded(copper_dark, 0.9));
}

void Box(float x, float y, float width, float height, uint edge = copper, uint inside = espresso_low)
{
    float u = Unit();
    Ui::Cut(x, y, width, height, u * 3, inside);
    Ui::Outline(x, y, width, height, u * 3, u * 1.1, Ui::Faded(copper_dark, float(edge & 255) / 255));
    Ui::Outline(x, y, width, height, u * 3, Hair(), edge);
}

void Icon(string name, float x, float y, float size, uint colour)
{
    Ui::Picture("icon_" + name, x, y, size, size, colour);
}

float Head(float x, float y, float width, string words, uint colour = rose)
{
    Ui::font = "cyberfall:heading";
    Ui::Text(x, y, Fitted(words.upper, width), colour);
    y += Ui::line_height + Unit() * 1.5;
    Ui::Rectangle(x, y, width, Hair(), Ui::Faded(colour == lime ? copper : colour, 0.55));
    return y + Unit() * 4;
}

float Pair(float x, float y, float width, string name, string value, uint colour = lime)
{
    Ui::font = "cyberfall:font_page";
    TextRight(x + width, y, value, colour);
    Ui::Text(x, y, Fitted(name, width - Ui::TextWidth(value) - Unit() * 4), cream);
    return y + Ui::line_height * 1.4;
}

float Words(float x, float y, float width, string words, uint colour = cream)
{
    Ui::font = "cyberfall:font_page";
    return y + Ui::Wrapped(x, y, width, words, colour);
}

void Bar(float x, float y, float width, float height, double share, uint colour)
{
    float u = Unit();
    Ui::Cut(x, y, width, height, u, 0x050403f0);
    if (share > 0)
    {
        Ui::Rectangle(x + u * 1.2, y + u * 1.2, (width - u * 2.4) * Math::Minimum(share, 1), height - u * 2.4, colour);
    }
    Ui::Outline(x, y, width, height, u, Hair(), copper_muted);
}

float LineTall()
{
    Ui::font = "cyberfall:font_mid";
    return Ui::line_height * 1.62;
}

uint LinesIn(float height)
{
    return uint(Math::Maximum(Math::Floor(height / LineTall()), 1));
}

float ListHead(float x, float y, float width, string name, string middle, string value)
{
    Ui::font = "cyberfall:font_small";
    Ui::Text(x, y, name, amber);
    TextRight(x + width * 0.8, y, middle, amber);
    TextRight(x + width, y, value, amber);
    Ui::Rectangle(x, y + Ui::line_height + Unit(), width, 1, Ui::Faded(copper, 0.4));
    return y + Ui::line_height + Unit() * 3;
}

bool Line(float x, float y, float width, string icon, string name, string middle, string value, bool live, uint colour = cream, uint value_colour = lime)
{
    float u       = Unit();
    float tall    = LineTall();
    float words   = y + (tall - Ui::line_height) * 0.5;
    float indent  = icon == "" ? 0 : Ui::line_height * 1.5;
    float ends    = middle != "" ? width * 0.8 - Ui::TextWidth(middle) : width - Ui::TextWidth(value);
    bool  clicked = Input::IsClicked(x - u * 3, y, width + u * 6, tall);
    if (live)
    {
        Ui::Cut(x - u * 3, y + 1, width + u * 6, tall - 2, u * 1.6, cyan_deep);
        Ui::Outline(x - u * 3, y + 1, width + u * 6, tall - 2, u * 1.6, Hair() * 1.2, cyan);
    }
    else if (Input::IsOver(x - u * 3, y, width + u * 6, tall))
    {
        Ui::Cut(x - u * 3, y + 1, width + u * 6, tall - 2, u * 1.6, 0x2a1a10c0);
    }
    if (icon != "")
    {
        Icon(icon, x, y + (tall - Ui::line_height * 1.1) * 0.5, Ui::line_height * 1.1, live ? cyan : amber);
    }
    Ui::Text(x + indent, words, Fitted(name, ends - indent - u * 4), live ? 0xffffffff : colour);
    TextRight(x + width * 0.8, words, middle, value_colour);
    TextRight(x + width, words, value, value_colour);
    if (clicked && live)
    {
        Input::Press("base:menu_select");
    }
    return clicked && !live;
}

void Slide(float x, float y, float height, uint first, uint fits, uint count)
{
    if (count > fits)
    {
        Ui::Rectangle(x, y, Unit(), height, Ui::Faded(copper_dark, 0.6));
        Ui::Rectangle(x, y + height * first / count, Unit(), height * fits / count, copper);
    }
}

bool Button(float x, float y, float width, float height, string words, bool live, bool possible = true, uint edge = lime)
{
    float u       = Unit();
    bool  pointed = possible && Input::IsOver(x, y, width, height);
    Ui::Cut(x, y, width, height, u * 2.5, live && possible ? edge : pointed ? 0x2a1a10f5 : espresso_low);
    Ui::Outline(x, y, width, height, u * 2.5, Hair() * 1.3, !possible ? switched_off : live || pointed ? edge : copper);
    Ui::Text(x + (width - Ui::TextWidth(words)) * 0.5, y + (height - Ui::line_height) * 0.5, words, !possible ? switched_off : live ? ink : pointed ? edge : cream);
    return possible && Input::IsClicked(x, y, width, height);
}

float TabWide(string words)
{
    Ui::font = "cyberfall:tab";
    return Ui::TextWidth(words) + Unit() * 16;
}

void Digits(float right, float y, string words, uint colour, bool is_small = false)
{
    if (is_small)
    {
        Ui::font = "cyberfall:number_small";
    }
    else
    {
        Ui::font = "cyberfall:number_big";
    }
    TextRight(right, y, words, colour);
}

string Padded(int64 number, uint length)
{
    string words = "" + number;
    while (words.length < length)
    {
        words = " " + words;
    }
    return words;
}

bool Tab(float x, float y, float height, string words, bool live)
{
    float u     = Unit();
    float width = TabWide(words);
    if (live)
    {
        Ui::Cut(x, y, width, height, u * 2.5, lime);
    }
    Ui::Text(x + u * 8, y + (height - Ui::line_height) * 0.5, words, live ? ink : Input::IsOver(x, y, width, height) ? cream : rose);
    return !live && Input::IsClicked(x, y, width, height);
}

void TabStrip(float x, float y, float width, float height)
{
    Ui::Outline(x, y, width, height, Unit() * 2.5, Hair(), copper);
}

void Tick(float x, float y, float size, uint colour, bool done, bool failed)
{
    Ui::Outline(x, y, size, size, size * 0.12, Hair() * 1.2, colour);
    if (done || failed)
    {
        Icon(done ? "check" : "error", x + size * 0.08, y + size * 0.08, size * 0.84, colour);
    }
}

float ShellWide()
{
    return Math::Minimum(Ui::width * 0.9, Ui::height * 1.62);
}

float ShellLeft()
{
    return (Ui::width - ShellWide()) * 0.5;
}

float TabTall()
{
    return Ui::height * 0.046;
}

float MainTop()
{
    return Ui::height * 0.108;
}

float MainTall()
{
    return Ui::height * 0.787;
}

float PageLeft()
{
    return ShellLeft() + Unit() * 7;
}

float PageWide()
{
    return ShellWide() - Unit() * 14;
}

float PageTop()
{
    return MainTop() + TabTall() + Unit() * 12;
}

float PageTall()
{
    return MainTop() + MainTall() - Unit() * 7 - PageTop();
}

Content::Location PlaceNow()
{
    Content::Location place = World::LocationAt(player.position);
    while (place.exists && place.name == "" && place.within.exists)
    {
        place = place.within;
    }
    return place;
}

void Plate(float x, float y, float height, string picture, float shape, string words, string below, float width, uint colour = rose)
{
    float u = Unit();
    Ui::Picture(picture, x, y + height * 0.16, height * 0.68 * shape, height * 0.68);
    x += height * 0.68 * shape + u * 5;
    Ui::font = "cyberfall:heading";
    Ui::Text(x, y + height * 0.42 - Ui::line_height * 0.6, Fitted(words.upper, width), colour);
    Ui::font = "cyberfall:font_small";
    Ui::Text(x, y + height * 0.62, Fitted(below.upper, width), amber);
}

void Shell(string who, string role, uint role_colour = amber)
{
    float             x     = ShellLeft();
    float             y     = Ui::height * 0.026;
    float             tall  = Ui::height * 0.07;
    float             right = x + ShellWide() * 0.66;
    Content::Location place = PlaceNow();
    Veil(0.55);
    Frame(x, y, ShellWide(), tall);
    Plate(x + Unit() * 7, y, tall, "saguaro_mark", 0.77, place.exists ? place.name : World::scene.name, place.exists && place.kind.exists ? place.kind.name : "District", ShellWide() * 0.5);
    Plate(right, y, tall, "sunset_seal", 1, who, "", ShellWide() * 0.26);
    Ui::Text(right + tall * 0.68 + Unit() * 5, y + tall * 0.59, role.upper, role_colour);
    Frame(x, MainTop(), ShellWide(), MainTall());
    Ui::Rectangle(x + Unit() * 3, PageTop() - Unit() * 4, ShellWide() - Unit() * 6, Hair(), Ui::Faded(copper, 0.55));
}

void ShellFoot(string about, string keys, uint colour = lime)
{
    float y    = Ui::height * 0.907;
    float tall = Ui::height * 0.055;
    Frame(ShellLeft(), y, ShellWide(), tall);
    Ui::font = "cyberfall:font_small";
    Ui::Text(ShellLeft() + Unit() * 10, y + (tall - Ui::line_height) * 0.5, Fitted(about.upper, ShellWide() - Ui::TextWidth(keys) - Unit() * 26), colour);
    Ui::Help(ShellLeft() + ShellWide() - Unit() * 10 - Ui::TextWidth(keys), y + (tall - Ui::line_height) * 0.5, keys, rose, lime);
}

void PageNote(string words, uint colour = lime)
{
    Ui::font = "cyberfall:heading";
    TextRight(PageLeft() + PageWide() - Unit() * 3, MainTop() + Unit() * 4 + (TabTall() - Ui::line_height) * 0.5, words, colour);
}

string MoneyShown()
{
    return Trade::money.name.upper + ": " + Trade::Coins(player);
}

bool IsAmmunition(Content::Prototype kind)
{
    return kind.mesh.Contains("ammo") || kind.mesh.Contains("rounds");
}

bool IsFood(Content::Prototype kind)
{
    return kind.mesh.Contains("cup") || kind.mesh.Contains("can") || kind.mesh.Contains("carton") || kind.mesh.Contains("taco") || kind.mesh.Contains("mushroom") || kind.mesh.Contains("smokes");
}

bool IsLong(Content::Prototype kind)
{
    return kind.mesh.Contains("rifle") || kind.mesh.Contains("carbine") || kind.mesh.Contains("shotgun") || kind.mesh.Contains("smg");
}

string KindOf(Content::Prototype kind)
{
    return kind.weapon.exists ? "Weapon" : kind.garment.exists ? "Clothing" : kind.remedy.exists ? "Medical" : kind.implant.exists ? "Cyberware" : IsAmmunition(kind) ? "Ammunition" : kind == Trade::money ? "Money" : "Goods";
}

string SlotIcon(string slot)
{
    return slot == "headwear" ? "hat" : slot == "handwear" ? "gloves" : slot == "footwear" ? "boots" : "outfit";
}

string IconOf(Content::Prototype kind)
{
    return kind.weapon.exists             ? (kind.weapon.handling.kind != "shot" ? "blade" : IsLong(kind) ? "rifle" : "pistol")
         : kind.garment.exists            ? SlotIcon(kind.garment.slot)
         : kind.remedy.exists             ? "health"
         : kind.implant.exists            ? "cyberware"
         : kind == Trade::money           ? "credits"
         : IsAmmunition(kind)             ? "ammo"
         : kind.mesh.Contains("key")      ? "key"
         : kind.mesh.Contains("lockpick") ? "tool"
         : kind.mesh.Contains("papers")   ? "papers"
         : kind.mesh.Contains("bottle")   ? "bottle"
         : kind.mesh.Contains("parts")    ? "settings"
         : IsFood(kind)                   ? "food"
         :                                  "crate";
}

Content::Prototype asked_rounds;
string             asked_users = "";

string UsersOf(Content::Prototype rounds)
{
    if (rounds == asked_rounds)
    {
        return asked_users;
    }
    string names = "";
    foreach (auto kind : Content::every_prototype)
    {
        if (kind.weapon.exists && kind.weapon.ammunition == rounds && names.length < 70)
        {
            names += (names == "" ? "" : ", ") + kind.name;
        }
    }
    asked_rounds = rounds;
    asked_users  = names;
    return names;
}

string AboutOf(Content::Prototype kind)
{
    return kind.weapon.exists                      ? (kind.weapon.ammunition.exists ? "Fires " + kind.weapon.ammunition.name + "." : "Needs no ammunition.")
         : kind.garment.exists                     ? "Something to wear."
         : kind.remedy.exists                      ? "Restores " + Math::Round(kind.remedy.heals) + " health."
         : kind.implant.exists                     ? kind.implant.about
         : kind == Trade::money                    ? "What everybody here takes."
         : IsAmmunition(kind)                      ? "Fits " + UsersOf(kind) + "."
         : kind == player.lockpicking.tool         ? "Opens locks, until it breaks."
         : kind.mesh.Contains("parts")             ? "Repairs weapons and broken machines."
         : kind.mesh.Contains("key")               ? "Fits one lock."
         :                                           "Worth something to somebody.";
}

void ItemPicture(Content::Prototype kind, float x, float y, float width, float height)
{
    bool  worn = kind.garment.exists && kind.garment.picture != "";
    float size = worn ? height : kind.weapon.exists ? Math::Minimum(width, height * (IsLong(kind) || !kind.weapon.ammunition.exists ? 1.6 : 1.15)) : Math::Minimum(width, height);
    if (worn)
    {
        Ui::Picture(kind.garment.picture, x + (width - size * 0.5) * 0.5, y, size * 0.5, size);
        return;
    }
    if (kind.implant.exists)
    {
        Icon("cyberware", x + (width - size) * 0.5, y + (height - size) * 0.5, size, copper);
        return;
    }
    Ui::Picture("item_" + kind.mesh, x + (width - size) * 0.5, y + (height - size) * 0.5, size, size);
}

bool IsBusy()
{
    return Input::is_paused || Input::menu_open || Inventory::is_open || Dialogue::is_active || Message::is_open || Computer::is_open || Lift::is_open || Law::is_open || Implant::is_open || player.is_down || Game::at_title;
}

float ThirdWide()
{
    return Ui::width / 3;
}

float Plain(float x, float y, float width, string words, uint colour, float shown = 1)
{
    uint  dark  = Ui::Faded(0x000000ff, shown * 0.6);
    float reach = Math::Maximum(1, Unit() * 0.6);
    Ui::Wrapped(x - reach, y,         width, words, dark);
    Ui::Wrapped(x + reach, y,         width, words, dark);
    Ui::Wrapped(x,         y - reach, width, words, dark);
    Ui::Wrapped(x,         y + reach, width, words, dark);
    return Ui::Wrapped(x, y, width, words, Ui::Faded(colour, shown));
}

void Chip(float x, float y, float width, float height, float shown = 1)
{
    float u = Unit();
    Ui::Claim(x, y, width, height);
    Ui::Cut(x, y, width, height, u * 3, Ui::Faded(0x0d0a09e0, shown));
    Ui::Outline(x, y, width, height, u * 3, u * 1.1, Ui::Faded(copper_dark, shown));
    Ui::Outline(x, y, width, height, u * 3, Hair(), Ui::Faded(copper, shown));
}

void Bracket(float x, float y, float width, float height)
{
    float u     = Unit();
    float cut   = u * 4;
    float side  = height * 0.22;
    float thick = Math::Maximum(1, u * 0.9);
    Ui::Claim(x, y, width, height);
    Ui::Cut(x, y, width, height, cut, 0x0d0a09b0);
    for (int end = 0; end < 2; end++)
    {
        float edge = end == 0 ? y : y + height;
        float way  = end == 0 ? 1 : -1;
        Ui::Line(x + cut,         edge,             x + width - cut, edge,                    thick, amber);
        Ui::Line(x + cut,         edge,             x,               edge + way * cut,        thick, amber);
        Ui::Line(x + width - cut, edge,             x + width,       edge + way * cut,        thick, amber);
        Ui::Line(x,               edge + way * cut, x,               edge + way * (cut + side), thick, amber);
        Ui::Line(x + width,       edge + way * cut, x + width,       edge + way * (cut + side), thick, amber);
    }
}

void Popup(float x, float y, float width, float height)
{
    Veil(0.35);
    Frame(x, y, width, height);
}

const uint page_count = 6;

string PageName(uint index)
{
    return index == 0 ? "CHARACTER" : index == 1 ? "PERKS" : index == 2 ? "INVENTORY" : index == 3 ? "JOURNAL" : index == 4 ? "STANDING" : "MAP";
}

uint PageTabs(uint shown)
{
    float x     = PageLeft();
    float y     = MainTop() + Unit() * 4;
    float width = 0;
    uint  goes  = shown;
    for (uint index = 0; index < page_count; index++)
    {
        width += TabWide(PageName(index));
    }
    TabStrip(x, y, width, TabTall());
    for (uint index = 0; index < page_count; index++)
    {
        goes = Tab(x, y, TabTall(), PageName(index), index == shown) ? index : goes;
        x   += TabWide(PageName(index));
    }
    return goes;
}
