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

float box_width()
{
    return ui::width - margin * 2;
}

float box_height()
{
    return ui::height - head - foot;
}

float metres_per_pixel()
{
    return span / box_width();
}

float across(vector3 place)
{
    return margin + box_width() * 0.5 + (place.x - middle.x) / metres_per_pixel();
}

float down(vector3 place)
{
    return head + box_height() * 0.5 + (place.z - middle.z) / metres_per_pixel();
}

vector3 place_at(float x, float y)
{
    return vector3(middle.x + (x - margin - box_width() * 0.5) * metres_per_pixel(), 0, middle.z + (y - head - box_height() * 0.5) * metres_per_pixel());
}

void show_player()
{
    middle    = map::player;
    pointer_x = margin + box_width() * 0.5;
    pointer_y = head + box_height() * 0.5;
}

void set_map(bool open)
{
    is_open          = open;
    is_held          = false;
    is_placed        = is_placed && open;
    input::menu_open = open;
}

float pixels_to(map::mark mark)
{
    return vector3(across(mark.position) - pointer_x, 0, down(mark.position) - pointer_y).length;
}

void mark_place()
{
    foreach (map::mark mark : map::marks)
    {
        if (mark.is_waypoint && pixels_to(mark) < touch)
        {
            map::clear_waypoint();
            return;
        }
    }
    map::set_waypoint(place_at(pointer_x, pointer_y));
}

void on_action_pressed(content::action action)
{
    if (is_open && (action == "base:map" || action == "base:menu_back"))
    {
        set_map(false);
    }
    else if (action == "base:map" && !input::menu_open && !dialogue::is_active && !player.is_down)
    {
        set_map(true);
    }
    else if (is_open && action == "base:menu_click")
    {
        is_held = true;
        dragged = 0;
    }
    else if (is_open && action == "base:menu_select")
    {
        show_player();
    }
}

void on_action_released(content::action action)
{
    if (is_open && is_held && action == "base:menu_click")
    {
        is_held = false;
        if (dragged < still)
        {
            mark_place();
        }
    }
}

void move_view(float seconds)
{
    float   slide = box_width() * metres_per_pixel() * slide_speed * seconds;
    vector3 under = place_at(pointer_x, pointer_y);
    dragged += math::absolute(input::look_x) + math::absolute(input::look_y);
    if (is_held && dragged >= still)
    {
        middle -= vector3(input::look_x, 0, input::look_y) * metres_per_pixel();
    }
    else if (!is_held)
    {
        pointer_x = math::clamped(pointer_x + input::look_x, margin, margin + box_width());
        pointer_y = math::clamped(pointer_y + input::look_y, head, head + box_height());
    }
    if (input::wheel != 0)
    {
        span    = math::clamped(span * math::power(0.85, input::wheel), closest, math::maximum(map::size * 1.4, closest));
        middle += (under - place_at(pointer_x, pointer_y));
    }
    middle += vector3((input::is_down("base:menu_right") ? slide : 0) - (input::is_down("base:menu_left") ? slide : 0), 0, (input::is_down("base:menu_down") ? slide : 0) - (input::is_down("base:menu_up") ? slide : 0));
    middle  = vector3(math::clamped(middle.x, 0, map::size), 0, math::clamped(middle.z, 0, map::size));
}

bool is_followed(map::mark mark)
{
    return mark.is_quest || mark.is_waypoint;
}

bool is_in_box(float x, float y)
{
    return x >= margin && x <= margin + box_width() && y >= head && y <= head + box_height();
}

void draw_label(float x, float y, string words, uint colour)
{
    float width = ui::text_width(words) + 16;
    float left  = math::clamped(x - width * 0.5, margin, margin + box_width() - width);
    ui::rounded(left, y, width, ui::line_height + 6, 4, 1, label);
    ui::text(left + 8, y + 3, words, colour);
}

void draw_area(map::mark mark)
{
    float x     = across(mark.position);
    float y     = down(mark.position);
    float reach = mark.radius / metres_per_pixel();
    if (reach > touch && is_in_box(x - reach, y - reach) && is_in_box(x + reach, y + reach))
    {
        ui::rounded(x - reach, y - reach, reach * 2, reach * 2, reach, 1, ui::faded(pink, 0.14));
    }
}

void draw_mark(map::mark mark)
{
    float x      = across(mark.position);
    float y      = down(mark.position);
    float held_x = math::clamped(x, margin + touch, margin + box_width() - touch);
    float held_y = math::clamped(y, head + touch, head + box_height() - touch);
    uint  colour = mark.is_waypoint ? cactus : mark.is_quest ? pink : ui::faded(sand, mark.is_discovered ? 1 : 0.5);
    float size   = is_followed(mark) ? 30 : 26;
    if (!is_in_box(x, y))
    {
        if (is_followed(mark))
        {
            ui::picture("map_arrow", held_x - 11, held_y - 11, 22, 22, colour, vector3(x - held_x, 0, y - held_y).yaw * -1 + 90);
        }
        return;
    }
    ui::picture(mark.icon, x - size * 0.5 + 1, y - (mark.is_waypoint ? size * 0.88 : size * 0.5) + 1, size, size, 0x000000b0);
    ui::picture(mark.icon, x - size * 0.5, y - (mark.is_waypoint ? size * 0.88 : size * 0.5), size, size, colour);
    if (mark.is_place && mark.is_discovered && mark.location.kind.exists && mark.location.kind.every_visit)
    {
        draw_label(x, y + size * 0.5 + 2, mark.title.upper, sand);
    }
}

void draw_player()
{
    float x = across(map::player);
    float y = down(map::player);
    if (is_in_box(x, y))
    {
        ui::picture(map::player_icon, x - 15, y - 15, 32, 32, 0x000000c0, map::is_elsewhere ? 0 : map::heading);
        ui::picture(map::player_icon, x - 15, y - 15, 30, 30, 0xffffffff, map::is_elsewhere ? 0 : map::heading);
    }
}

void draw_pointed()
{
    map::mark pointed;
    float     nearest = touch;
    foreach (map::mark mark : map::marks)
    {
        if (pixels_to(mark) <= nearest)
        {
            nearest = pixels_to(mark);
            pointed = mark;
        }
    }
    if (pointed.is_place || is_followed(pointed) || pointed.is_note)
    {
        draw_label(pointer_x, pointer_y + 24, (pointed.is_waypoint ? "Your mark" : pointed.is_discovered ? pointed.title : "Undiscovered") + "   " + math::round(pointed.distance) + " m", pointed.is_waypoint ? cactus : is_followed(pointed) ? pink : sand);
    }
    ui::line(pointer_x - 9, pointer_y, pointer_x + 9, pointer_y, 1.5, ui::white);
    ui::line(pointer_x, pointer_y - 9, pointer_x, pointer_y + 9, 1.5, ui::white);
}

void draw_scale()
{
    float metres = 10;
    while (metres / metres_per_pixel() < 70)
    {
        metres *= metres / metres_per_pixel() * 2 >= 70 ? 2 : metres / metres_per_pixel() * 5 >= 70 ? 5 : 10;
    }
    float length = metres / metres_per_pixel();
    float left   = margin + box_width() - length - 20;
    float bottom = head + box_height() - 18;
    ui::rounded(left - 12, bottom - ui::line_height - 10, length + 24, ui::line_height + 20, 4, 1, label);
    ui::text(left + (length - ui::text_width("" + math::round(metres) + " m")) * 0.5, bottom - ui::line_height - 5, "" + math::round(metres) + " m", sand);
    ui::rectangle(left, bottom, length, 2, pink);
}

void draw_map()
{
    string help = "DRAG TO MOVE   WHEEL TO ZOOM   CLICK TO SET OR CLEAR YOUR MARK   " + keys_of("base:menu_select") + " FIND YOURSELF   " + keys_of("base:map") + " CLOSE";
    ui::rectangle(0, 0, ui::width, ui::height, behind);
    panel(margin - 14, head - 48, box_width() + 28, box_height() + 48 + foot - 6, 10);
    glowing_centered(ui::width * 0.5, head - ui::line_height - 8, map::scene.name.upper, pink_text);
    if (quest::followed.exists)
    {
        text_right(margin + box_width() - 8, head - ui::line_height - 8, quest::followed.name.upper, cactus);
    }
    map::draw(margin, head, box_width(), box_height(), middle, span);
    foreach (map::mark mark : map::marks)
    {
        if (mark.is_quest)
        {
            draw_area(mark);
        }
    }
    foreach (map::mark mark : map::marks)
    {
        draw_mark(mark);
    }
    draw_player();
    draw_scale();
    draw_pointed();
    ui::font = "cyberfall:font_page";
    ui::text((ui::width - ui::text_width(help)) * 0.5, head + box_height() + 14, help, pink_text_dim);
}

void on_update(float seconds)
{
    if (is_open && player.is_down)
    {
        set_map(false);
    }
    if (!is_open || input::is_paused)
    {
        return;
    }
    if (!is_placed)
    {
        is_placed = true;
        span      = math::minimum(span, math::maximum(map::size * 1.4, closest));
        show_player();
    }
    move_view(seconds);
    draw_map();
}
