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
vector3 middle;
float   span      = 900;
float   pointer_x = 0;
float   pointer_y = 0;
float   dragged   = 0;

float BoxWidth()
{
    return ui::width - margin * 2;
}

float BoxHeight()
{
    return ui::height - head - foot;
}

float MetresPerPixel()
{
    return span / BoxWidth();
}

float Across(vector3 place)
{
    return margin + BoxWidth() * 0.5 + (place.x - middle.x) / MetresPerPixel();
}

float Down(vector3 place)
{
    return head + BoxHeight() * 0.5 + (place.z - middle.z) / MetresPerPixel();
}

vector3 PlaceAt(float x, float y)
{
    return vector3(middle.x + (x - margin - BoxWidth() * 0.5) * MetresPerPixel(), 0, middle.z + (y - head - BoxHeight() * 0.5) * MetresPerPixel());
}

void ShowPlayer()
{
    middle = map::player;
}

void SetMap(bool open)
{
    is_open          = open;
    is_held          = false;
    is_placed        = is_placed && open;
    input::menu_open = open;
}

float PixelsTo(map::mark mark)
{
    return vector3(Across(mark.position) - pointer_x, 0, Down(mark.position) - pointer_y).length;
}

void MarkPlace()
{
    foreach (map::mark mark : map::marks)
    {
        if (mark.is_waypoint && PixelsTo(mark) < touch)
        {
            map::clear_waypoint();
            return;
        }
    }
    map::set_waypoint(PlaceAt(pointer_x, pointer_y));
}

void on_action_pressed(content::action action)
{
    if (is_open && (action == "base:map" || action == "base:menu_back"))
    {
        SetMap(false);
    }
    else if (action == "base:map" && !input::menu_open && !dialogue::is_active && !player.is_down)
    {
        SetMap(true);
    }
    else if (is_open && action == "base:menu_click" && IsInBox(input::pointer_x, input::pointer_y))
    {
        is_held = true;
        dragged = 0;
    }
    else if (is_open && action == "base:menu_select")
    {
        ShowPlayer();
    }
}

void on_action_released(content::action action)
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
    vector3 under = PlaceAt(input::pointer_x, input::pointer_y);
    vector3 moved = vector3(input::pointer_x - pointer_x, 0, input::pointer_y - pointer_y);
    dragged  += moved.length;
    pointer_x = input::pointer_x;
    pointer_y = input::pointer_y;
    if (is_held && dragged >= still)
    {
        middle -= moved * MetresPerPixel();
    }
    if (input::wheel != 0)
    {
        span    = math::clamped(span * math::power(0.85, input::wheel), closest, math::maximum(map::size * 1.4, closest));
        middle += (under - PlaceAt(pointer_x, pointer_y));
    }
    middle += vector3((input::is_down("base:menu_right") ? slide : 0) - (input::is_down("base:menu_left") ? slide : 0), 0, (input::is_down("base:menu_down") ? slide : 0) - (input::is_down("base:menu_up") ? slide : 0));
    middle  = vector3(math::clamped(middle.x, 0, map::size), 0, math::clamped(middle.z, 0, map::size));
}

bool IsFollowed(map::mark mark)
{
    return mark.is_quest || mark.is_waypoint;
}

bool IsInBox(float x, float y)
{
    return x >= margin && x <= margin + BoxWidth() && y >= head && y <= head + BoxHeight();
}

void DrawLabel(float x, float y, string words, uint colour)
{
    float width = ui::text_width(words) + 16;
    float left  = math::clamped(x - width * 0.5, margin, margin + BoxWidth() - width);
    ui::rounded(left, y, width, ui::line_height + 6, 4, 1, label);
    ui::text(left + 8, y + 3, words, colour);
}

void DrawArea(map::mark mark)
{
    float x     = Across(mark.position);
    float y     = Down(mark.position);
    float reach = mark.radius / MetresPerPixel();
    if (reach > touch && IsInBox(x - reach, y - reach) && IsInBox(x + reach, y + reach))
    {
        ui::rounded(x - reach, y - reach, reach * 2, reach * 2, reach, 1, ui::faded(pink, 0.14));
    }
}

void DrawMark(map::mark mark)
{
    float x      = Across(mark.position);
    float y      = Down(mark.position);
    float held_x = math::clamped(x, margin + touch, margin + BoxWidth() - touch);
    float held_y = math::clamped(y, head + touch, head + BoxHeight() - touch);
    uint  colour = mark.is_waypoint ? cactus : mark.is_quest ? pink : ui::faded(sand, mark.is_discovered ? 1 : 0.5);
    float size   = IsFollowed(mark) ? 30 : 26;
    if (!IsInBox(x, y))
    {
        if (IsFollowed(mark))
        {
            ui::picture("map_arrow", held_x - 11, held_y - 11, 22, 22, colour, vector3(x - held_x, 0, y - held_y).yaw * -1 + 90);
        }
        return;
    }
    ui::picture(mark.icon, x - size * 0.5 + 1, y - (mark.is_waypoint ? size * 0.88 : size * 0.5) + 1, size, size, 0x000000b0);
    ui::picture(mark.icon, x - size * 0.5, y - (mark.is_waypoint ? size * 0.88 : size * 0.5), size, size, colour);
    if (mark.is_place && mark.is_discovered && mark.location.kind.exists && mark.location.kind.every_visit)
    {
        DrawLabel(x, y + size * 0.5 + 2, mark.title.upper, sand);
    }
}

void DrawPlayer()
{
    float x = Across(map::player);
    float y = Down(map::player);
    if (IsInBox(x, y))
    {
        ui::picture(map::player_icon, x - 15, y - 15, 32, 32, 0x000000c0, map::is_elsewhere ? 0 : map::heading);
        ui::picture(map::player_icon, x - 15, y - 15, 30, 30, 0xffffffff, map::is_elsewhere ? 0 : map::heading);
    }
}

void DrawPointed()
{
    map::mark pointed;
    float     nearest = touch;
    foreach (map::mark mark : map::marks)
    {
        if (PixelsTo(mark) <= nearest)
        {
            nearest = PixelsTo(mark);
            pointed = mark;
        }
    }
    if (pointed.is_place || IsFollowed(pointed) || pointed.is_note)
    {
        DrawLabel(pointer_x, pointer_y + 24, (pointed.is_waypoint ? "Your mark" : pointed.is_discovered ? pointed.title : "Undiscovered") + "   " + math::round(pointed.distance) + " m", pointed.is_waypoint ? cactus : IsFollowed(pointed) ? pink : sand);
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
    ui::rounded(left - 12, bottom - ui::line_height - 10, length + 24, ui::line_height + 20, 4, 1, label);
    ui::text(left + (length - ui::text_width("" + math::round(metres) + " m")) * 0.5, bottom - ui::line_height - 5, "" + math::round(metres) + " m", sand);
    ui::rectangle(left, bottom, length, 2, pink);
}

void DrawMap()
{
    string help = "DRAG TO MOVE   WHEEL TO ZOOM   CLICK TO SET OR CLEAR YOUR MARK   " + KeysOf("base:menu_select") + " FIND YOURSELF   " + KeysOf("base:map") + " CLOSE";
    ui::rectangle(0, 0, ui::width, ui::height, behind);
    Panel(margin - 14, head - 48, BoxWidth() + 28, BoxHeight() + 48 + foot - 6, 10);
    GlowingCentered(ui::width * 0.5, head - ui::line_height - 8, map::scene.name.upper, pink_text);
    if (quest::followed.exists)
    {
        TextRight(margin + BoxWidth() - 8, head - ui::line_height - 8, quest::title(quest::followed).upper, cactus);
    }
    map::draw(margin, head, BoxWidth(), BoxHeight(), middle, span);
    foreach (map::mark mark : map::marks)
    {
        if (mark.is_quest)
        {
            DrawArea(mark);
        }
    }
    foreach (map::mark mark : map::marks)
    {
        DrawMark(mark);
    }
    DrawPlayer();
    DrawScale();
    DrawPointed();
    ui::font = "cyberfall:font_page";
    ui::help((ui::width - ui::text_width(help)) * 0.5, head + BoxHeight() + 14, help, pink_text_dim, cactus);
}

void on_update(float seconds)
{
    if (is_open && player.is_down)
    {
        SetMap(false);
    }
    if (!is_open || input::is_paused)
    {
        return;
    }
    if (!is_placed)
    {
        is_placed = true;
        span      = math::minimum(span, math::maximum(map::size * 1.4, closest));
        ShowPlayer();
    }
    MoveView(seconds);
    DrawMap();
}
