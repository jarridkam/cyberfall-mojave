#include "salvage.as"

const float margin      = 48;
const float head        = 86;
const float foot        = 72;
const float closest     = 120;
const float still       = 6;
const float touch       = 16;
const float slide_speed = 0.6;
const uint  behind      = 0x000000d9;
const uint  sand        = 0xffd999ff;
const uint  label       = 0x08050de6;

bool    is_open   = false;
bool    is_held   = false;
bool    is_placed = false;
Vector3 middle;
float   span      = 900;
float   pointer_x = 0;
float   pointer_y = 0;
float   dragged   = 0;

float BoxWidth()
{
    return Ui::width - margin * 2;
}

float BoxHeight()
{
    return Ui::height - head - foot;
}

float MetresPerPixel()
{
    return span / BoxWidth();
}

float Across(Vector3 place)
{
    return margin + BoxWidth() * 0.5 + (place.x - middle.x) / MetresPerPixel();
}

float Down(Vector3 place)
{
    return head + BoxHeight() * 0.5 + (place.z - middle.z) / MetresPerPixel();
}

Vector3 PlaceAt(float x, float y)
{
    return Vector3(middle.x + (x - margin - BoxWidth() * 0.5) * MetresPerPixel(), 0, middle.z + (y - head - BoxHeight() * 0.5) * MetresPerPixel());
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
    return x >= margin && x <= margin + BoxWidth() && y >= head && y <= head + BoxHeight();
}

void DrawLabel(float x, float y, string words, uint colour)
{
    float width = Ui::TextWidth(words) + 16;
    float left  = Math::Clamped(x - width * 0.5, margin, margin + BoxWidth() - width);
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
        Ui::Rounded(x - reach, y - reach, reach * 2, reach * 2, reach, 1, Ui::Faded(pink, 0.14));
    }
}

void DrawMark(Map::Mark mark)
{
    float x      = Across(mark.position);
    float y      = Down(mark.position);
    float held_x = Math::Clamped(x, margin + touch, margin + BoxWidth() - touch);
    float held_y = Math::Clamped(y, head + touch, head + BoxHeight() - touch);
    uint  colour = mark.is_waypoint ? cactus : mark.is_quest ? pink : Ui::Faded(sand, mark.is_discovered ? 1 : 0.5);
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
        Ui::Picture(Map::player_icon, x - 15, y - 15, 30, 30, 0xffffffff, Map::is_elsewhere ? 0 : Map::heading);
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
        DrawLabel(pointer_x, pointer_y + 24, (pointed.is_waypoint ? "Your mark" : pointed.is_discovered ? pointed.title : "Undiscovered") + "   " + Math::Round(pointed.distance) + " m", pointed.is_waypoint ? cactus : IsFollowed(pointed) ? pink : sand);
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
    float left   = margin + BoxWidth() - length - 20;
    float bottom = head + BoxHeight() - 18;
    Ui::Rounded(left - 12, bottom - Ui::line_height - 10, length + 24, Ui::line_height + 20, 4, 1, label);
    Ui::Text(left + (length - Ui::TextWidth("" + Math::Round(metres) + " m")) * 0.5, bottom - Ui::line_height - 5, "" + Math::Round(metres) + " m", sand);
    Ui::Rectangle(left, bottom, length, 2, pink);
}

void DrawMap()
{
    string help = "DRAG TO MOVE   WHEEL TO ZOOM   CLICK TO SET OR CLEAR YOUR MARK   " + KeysOf("base:menu_select") + " FIND YOURSELF   " + KeysOf("base:map") + " CLOSE";
    Ui::Rectangle(0, 0, Ui::width, Ui::height, behind);
    Panel(margin - 14, head - 48, BoxWidth() + 28, BoxHeight() + 48 + foot - 6, 10);
    GlowingCentered(Ui::width * 0.5, head - Ui::line_height - 8, Map::scene.name.upper, pink_text);
    if (Quest::followed.exists)
    {
        TextRight(margin + BoxWidth() - 8, head - Ui::line_height - 8, Quest::Title(Quest::followed).upper, cactus);
    }
    Map::Draw(margin, head, BoxWidth(), BoxHeight(), middle, span);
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
    DrawPointed();
    Ui::font = "cyberfall:font_page";
    Ui::Help((Ui::width - Ui::TextWidth(help)) * 0.5, head + BoxHeight() + 14, help, pink_text_dim, cactus);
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
