#include "../shared/oasis.as"

const float closest     = 120;
const float still       = 6;
const float touch       = 16;
const float slide_speed = 0.6;
const uint  sand        = 0xebd3a8ff;
const uint  label       = 0x0d0a09d0;
const uint  map_page    = 5;

bool    is_open   = false;
bool    is_held   = false;
bool    is_placed = false;
Vector3 middle;
float   span      = 420;
float   pointer_x = 0;
float   pointer_y = 0;
float   dragged   = 0;

float BoxWidth()
{
    return PageWide() * 0.76;
}

float BoxHeight()
{
    return PageTall();
}

float MetresPerPixel()
{
    return span / BoxWidth();
}

float Across(Vector3 place)
{
    return PageLeft() + BoxWidth() * 0.5 + (place.x - middle.x) / MetresPerPixel();
}

float Down(Vector3 place)
{
    return PageTop() + BoxHeight() * 0.5 + (place.z - middle.z) / MetresPerPixel();
}

Vector3 PlaceAt(float x, float y)
{
    return Vector3(middle.x + (x - PageLeft() - BoxWidth() * 0.5) * MetresPerPixel(), 0, middle.z + (y - PageTop() - BoxHeight() * 0.5) * MetresPerPixel());
}

void Leave(uint page)
{
    SetMap(false);
    Event::Send("cyberfall:open_page", player, player, page);
}

void ShowPlayer()
{
    middle = Map::player;
}

void SetMap(bool open)
{
    is_open          = open;
    is_held          = false;
    is_placed        = is_placed && open;
    Input::menu_open = open;
}

float PixelsTo(Map::Mark mark)
{
    return Vector3(Across(mark.position) - pointer_x, 0, Down(mark.position) - pointer_y).length;
}

void MarkPlace()
{
    foreach (Map::Mark mark : Map::marks)
    {
        if (mark.is_waypoint && PixelsTo(mark) < touch)
        {
            Map::ClearWaypoint();
            return;
        }
    }
    Map::SetWaypoint(PlaceAt(pointer_x, pointer_y));
}

void OnActionPressed(Content::Action action)
{
    if (is_open && (action == "base:map" || action == "base:menu_back"))
    {
        SetMap(false);
    }
    else if (action == "base:map" && !Input::menu_open && !Dialogue::is_active && !player.is_down)
    {
        SetMap(true);
    }
    else if (is_open && action == "base:menu_click" && IsInBox(Input::pointer_x, Input::pointer_y))
    {
        is_held = true;
        dragged = 0;
    }
    else if (is_open && action == "base:menu_select")
    {
        ShowPlayer();
    }
    else if (is_open && (action == "base:inventory" || action == "base:journal" || action == "base:character_sheet"))
    {
        Leave(action == "base:inventory" ? 2 : action == "base:journal" ? 3 : 0);
    }
}

void OnActionReleased(Content::Action action)
{
    if (is_open && is_held && action == "base:menu_click")
    {
        is_held = false;
        if (dragged < still)
        {
            MarkPlace();
        }
    }
}

void MoveView(float seconds)
{
    float   slide = BoxWidth() * MetresPerPixel() * slide_speed * seconds;
    Vector3 under = PlaceAt(Input::pointer_x, Input::pointer_y);
    Vector3 moved = Vector3(Input::pointer_x - pointer_x, 0, Input::pointer_y - pointer_y);
    dragged  += moved.length;
    pointer_x = Input::pointer_x;
    pointer_y = Input::pointer_y;
    if (is_held && dragged >= still)
    {
        middle -= moved * MetresPerPixel();
    }
    if (Input::wheel != 0)
    {
        span    = Math::Clamped(span * Math::Power(0.85, Input::wheel), closest, Math::Maximum(Map::size * 1.4, closest));
        middle += (under - PlaceAt(pointer_x, pointer_y));
    }
    middle += Vector3((Input::IsDown("base:menu_right") ? slide : 0) - (Input::IsDown("base:menu_left") ? slide : 0), 0, (Input::IsDown("base:menu_down") ? slide : 0) - (Input::IsDown("base:menu_up") ? slide : 0));
    middle  = Vector3(Math::Clamped(middle.x, 0, Map::size), 0, Math::Clamped(middle.z, 0, Map::size));
}

bool IsFollowed(Map::Mark mark)
{
    return mark.is_quest || mark.is_waypoint;
}

bool IsInBox(float x, float y)
{
    return x >= PageLeft() && x <= PageLeft() + BoxWidth() && y >= PageTop() && y <= PageTop() + BoxHeight();
}

void DrawLabel(float x, float y, string words, uint colour)
{
    float width = Ui::TextWidth(words) + 16;
    float left  = Math::Clamped(x - width * 0.5, PageLeft(), PageLeft() + BoxWidth() - width);
    Ui::Rounded(left, y, width, Ui::line_height + 6, 4, 1, label);
    Ui::Text(left + 8, y + 3, words, colour);
}

void DrawArea(Map::Mark mark)
{
    float x     = Across(mark.position);
    float y     = Down(mark.position);
    float reach = mark.radius / MetresPerPixel();
    if (reach > touch && IsInBox(x - reach, y - reach) && IsInBox(x + reach, y + reach))
    {
        Ui::Rounded(x - reach, y - reach, reach * 2, reach * 2, reach, 1, Ui::Faded(rose, 0.14));
    }
}

void DrawMark(Map::Mark mark)
{
    float x      = Across(mark.position);
    float y      = Down(mark.position);
    float held_x = Math::Clamped(x, PageLeft() + touch, PageLeft() + BoxWidth() - touch);
    float held_y = Math::Clamped(y, PageTop() + touch, PageTop() + BoxHeight() - touch);
    uint  colour = mark.is_waypoint ? lime : mark.is_quest ? rose : Ui::Faded(sand, mark.is_discovered ? 1 : 0.5);
    float size   = IsFollowed(mark) ? 30 : 26;
    if (!IsInBox(x, y))
    {
        if (IsFollowed(mark))
        {
            Ui::Picture("map_arrow", held_x - 11, held_y - 11, 22, 22, colour, Vector3(x - held_x, 0, y - held_y).yaw * -1 + 90);
        }
        return;
    }
    Ui::Picture(mark.icon, x - size * 0.5 + 1, y - (mark.is_waypoint ? size * 0.88 : size * 0.5) + 1, size, size, 0x000000b0);
    Ui::Picture(mark.icon, x - size * 0.5, y - (mark.is_waypoint ? size * 0.88 : size * 0.5), size, size, colour);
    if (mark.is_place && mark.is_discovered && mark.location.kind.exists && mark.location.kind.every_visit)
    {
        DrawLabel(x, y + size * 0.5 + 2, mark.title.upper, sand);
    }
}

void DrawPlayer()
{
    float x = Across(Map::player);
    float y = Down(Map::player);
    if (IsInBox(x, y))
    {
        Ui::Picture(Map::player_icon, x - 15, y - 15, 32, 32, 0x000000c0, Map::is_elsewhere ? 0 : Map::heading);
        Ui::Picture(Map::player_icon, x - 15, y - 15, 30, 30, lime, Map::is_elsewhere ? 0 : Map::heading);
    }
}

void DrawPointed()
{
    Map::Mark pointed;
    float     nearest = touch;
    foreach (Map::Mark mark : Map::marks)
    {
        if (PixelsTo(mark) <= nearest)
        {
            nearest = PixelsTo(mark);
            pointed = mark;
        }
    }
    if (pointed.is_place || IsFollowed(pointed) || pointed.is_note)
    {
        DrawLabel(pointer_x, pointer_y + 24, (pointed.is_waypoint ? "Your mark" : pointed.is_discovered ? pointed.title : "Undiscovered") + "   " + Math::Round(pointed.distance) + " m", pointed.is_waypoint ? lime : IsFollowed(pointed) ? rose : sand);
    }
}

void DrawScale()
{
    float metres = 10;
    while (metres / MetresPerPixel() < 70)
    {
        metres *= metres / MetresPerPixel() * 2 >= 70 ? 2 : metres / MetresPerPixel() * 5 >= 70 ? 5 : 10;
    }
    float length = metres / MetresPerPixel();
    float left   = PageLeft() + BoxWidth() - length - 20;
    float bottom = PageTop() + BoxHeight() - 18;
    Ui::Rounded(left - 12, bottom - Ui::line_height - 10, length + 24, Ui::line_height + 20, 4, 1, label);
    Ui::Text(left + (length - Ui::TextWidth("" + Math::Round(metres) + " m")) * 0.5, bottom - Ui::line_height - 5, "" + Math::Round(metres) + " m", sand);
    Ui::Rectangle(left, bottom, length, 2, copper);
}

string KindShown(Map::Mark mark)
{
    return mark.is_quest ? "Quest" : mark.is_waypoint ? "Your mark" : mark.location.kind.exists ? mark.location.kind.name : "Place";
}

string FarShown(Map::Mark mark)
{
    return mark.distance < 1000 ? "" + Math::Round(mark.distance) + " m" : Text::Fixed(mark.distance / 1000, 1) + " km";
}

Map::Mark Destination()
{
    Map::Mark found;
    foreach (Map::Mark mark : Map::marks)
    {
        if (mark.is_waypoint || (mark.is_quest && !found.is_waypoint && (!found.is_quest || mark.distance < found.distance)))
        {
            found = mark;
        }
    }
    return found;
}

void DrawDestination(float x, float y, float width, float height)
{
    float     u    = Unit();
    Map::Mark goal = Destination();
    Box(x, y, width, height);
    float row = Head(x + u * 7, y + u * 5, width - u * 14, "Destination");
    if (!IsFollowed(goal))
    {
        Words(x + u * 7, row, width - u * 14, Quest::followed.exists ? "You do not know the way yet. The journal says where. Ask people how to get there, or click the map to set a mark." : "None. Click the map to set a mark, or follow a quest in the journal.", faint);
        return;
    }
    if (goal.is_quest)
    {
        row = Words(x + u * 7, row, width - u * 14, Quest::Title(Quest::followed), lime) + u * 3;
    }
    row = Words(x + u * 7, row, width - u * 14, goal.is_waypoint ? "Your mark" : goal.title) + u * 4;
    Pair(x + u * 7, row, width - u * 14, "Distance", FarShown(goal));
}

float DrawLegendRow(float x, float y, string picture, string words, uint colour)
{
    float u = Unit();
    Ui::Picture(picture, x, y, u * 11, u * 11, colour);
    Ui::font = "cyberfall:font_page";
    Ui::Text(x + u * 17, y + u * 5.5 - Ui::line_height * 0.5, words, cream);
    return y + u * 15;
}

void DrawLegend(float x, float y, float width, float height)
{
    float u = Unit();
    Box(x, y, width, height);
    float row = Head(x + u * 7, y + u * 5, width - u * 14, "Legend") + u;
    x += u * 8;
    row = DrawLegendRow(x, row, Map::player_icon,        "You",           lime);
    row = DrawLegendRow(x, row, Map::quest_icon,         "Followed quest", rose);
    row = DrawLegendRow(x, row, "map_waypoint",          "Your mark",     lime);
    foreach (auto kind : Content::every_location_kind)
    {
        if (kind.icon.StartsWith("icon_") && row + u * 30 < y + height)
        {
            row = DrawLegendRow(x, row, kind.icon, kind.name, sand);
        }
    }
    Ui::Rectangle(x, row + u * 1.5, u * 11, u * 8, 0x6b412aff);
    Ui::Text(x + u * 17, row + u * 5.5 - Ui::line_height * 0.5, "Building", cream);
}

void DrawMap()
{
    float u     = Unit();
    float side  = PageLeft() + BoxWidth() + u * 4;
    float width = PageWide() - BoxWidth() - u * 4;
    Shell(player.name, "Level " + Player::level);
    PageNote(Map::scene.name.upper, rose);
    Map::Draw(PageLeft(), PageTop(), BoxWidth(), BoxHeight(), middle, span);
    foreach (Map::Mark mark : Map::marks)
    {
        if (mark.is_quest)
        {
            DrawArea(mark);
        }
    }
    foreach (Map::Mark mark : Map::marks)
    {
        DrawMark(mark);
    }
    DrawPlayer();
    DrawScale();
    Ui::Outline(PageLeft(), PageTop(), BoxWidth(), BoxHeight(), 0, Hair() * 1.6, copper);
    DrawDestination(side, PageTop(), width, PageTall() * 0.32);
    DrawLegend(side, PageTop() + PageTall() * 0.32 + u * 4, width, PageTall() * 0.68 - u * 4);
    ShellFoot("", "DRAG MOVE   WHEEL ZOOM   CLICK SET MARK   " + KeysOf("base:menu_select") + " FIND YOURSELF   " + KeysOf("base:menu_back") + " BACK");
    uint goes = PageTabs(map_page);
    if (goes != map_page)
    {
        Sound::Play("sound:tick");
        Leave(goes);
        return;
    }
    if (IsInBox(pointer_x, pointer_y))
    {
        DrawPointed();
    }
}

void OnUpdate(float seconds)
{
    if (is_open && player.is_down)
    {
        SetMap(false);
    }
    if (!is_open || Input::is_paused)
    {
        return;
    }
    if (!is_placed)
    {
        is_placed = true;
        span      = Math::Minimum(span, Math::Maximum(Map::size * 1.4, closest));
        ShowPlayer();
    }
    MoveView(seconds);
    DrawMap();
}
