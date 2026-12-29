#include "salvage.as"

const float half_view  = 80;
const float fading     = 18;
const float aim        = 5;
const float nearly_far = 400;
const float covering   = 28;
const float storey     = 3.5;
const uint  ground     = 0x0000008c;

const uint sand  = 0xffd999ff;
const uint north = 0xff594dff;

float strip_tall()
{
    return ui::height * 0.036;
}

float strip_width()
{
    return math::clamped(ui::height * 0.68, 300, ui::width * 0.6);
}

float share_of(float turn)
{
    return math::clamped((half_view - math::absolute(turn)) / fading, 0, 1);
}

float place_of(float turn)
{
    return ui::width * 0.5 + math::clamped(turn, -half_view, half_view) / half_view * strip_width() * 0.5;
}

string letter_of(int angle)
{
    return angle == 0 ? "N" : angle == 45 ? "NE" : angle == 90 ? "E" : angle == 135 ? "SE" : angle == 180 ? "S" : angle == 225 ? "SW" : angle == 270 ? "W" : angle == 315 ? "NW" : "";
}

bool is_covered(float place)
{
    foreach (map::mark mark : map::around)
    {
        if (!mark.is_inside && math::absolute(place_of(math::turn_between(map::heading, mark.bearing)) - place) < covering)
        {
            return true;
        }
    }
    return false;
}

void draw_directions(float top)
{
    for (int angle = 0; angle < 360; angle += 15)
    {
        float  turn   = math::turn_between(map::heading, angle);
        string letter = letter_of(angle);
        if (share_of(turn) == 0)
        {
            continue;
        }
        if (letter == "")
        {
            ui::rectangle(place_of(turn), top + strip_tall() * 0.5 - 4, 1, 8, ui::faded(sand, share_of(turn) * 0.45));
        }
        else
        {
            ui::text(place_of(turn) - ui::text_width(letter) * 0.5, top + (strip_tall() - ui::line_height) * 0.5, letter, ui::faded(angle == 0 ? north : sand, share_of(turn) * (is_covered(place_of(turn)) ? 0.2 : 0.8)));
        }
    }
}

void draw_step(float x, float y, float way, uint colour)
{
    ui::line(x - 5, y, x, y - 4 * way, 1.6, colour);
    ui::line(x, y - 4 * way, x + 5, y, 1.6, colour);
}

bool is_followed(map::mark mark)
{
    return mark.is_quest || mark.is_waypoint;
}

void draw_mark(map::mark mark, float top)
{
    float turn   = math::turn_between(map::heading, mark.bearing);
    float middle = top + strip_tall() * 0.5;
    float size   = is_followed(mark) ? 24 : math::mix(22, 15, math::minimum(mark.distance / nearly_far, 1));
    uint  colour = is_followed(mark) ? cactus : ui::faded(pink_pale, (mark.is_discovered ? 0.95 : 0.45) * share_of(turn));
    if (math::absolute(turn) > half_view)
    {
        if (is_followed(mark))
        {
            ui::picture("map_arrow", place_of(turn) + (turn > 0 ? 6 : -24), middle - 9, 18, 18, colour, turn > 0 ? 0 : 180);
        }
        return;
    }
    ui::picture(mark.icon, place_of(turn) - size * 0.5, middle - size * 0.5, size, size, colour);
    if (math::absolute(mark.height) > storey && mark.distance < nearly_far * 0.25)
    {
        draw_step(place_of(turn), mark.height > 0 ? top - 3 : top + strip_tall() + 3, mark.height > 0 ? 1 : -1, colour);
    }
}

string distance_of(map::mark mark)
{
    return mark.distance < 1000 ? "" + math::round(mark.distance) + " m" : text::fixed(mark.distance / 1000, 1) + " km";
}

string caption_of(map::mark mark)
{
    return (mark.is_waypoint ? "Your mark" : mark.is_discovered ? mark.title : "Undiscovered") + "   " + distance_of(mark);
}

void draw_compass()
{
    float     top     = ui::height * 0.012;
    float     width   = strip_width();
    float     nearest = aim;
    map::mark aimed;
    ui::rectangle((ui::width - width) * 0.5 - 30, top, width + 60, strip_tall(), ground);
    ui::rectangle((ui::width - width) * 0.5 - 30, top + strip_tall(), width + 60, 1, ui::faded(sand, 0.35));
    ui::rectangle(ui::width * 0.5 - 1, top, 2, strip_tall(), 0xffffffe6);
    draw_directions(top);
    foreach (map::mark mark : map::around)
    {
        float turn = math::absolute(math::turn_between(map::heading, mark.bearing));
        if (mark.is_inside)
        {
            continue;
        }
        draw_mark(mark, top);
        if (turn < nearest || (is_followed(mark) && turn < aim))
        {
            nearest = turn;
            aimed   = mark;
        }
    }
    if (nearest < aim)
    {
        ui::centered(ui::width * 0.5, top + strip_tall() + 6, caption_of(aimed).upper, is_followed(aimed) ? cactus : sand);
    }
}

void on_update()
{
    if (!input::is_paused && !input::menu_open && !dialogue::is_active && !player.is_down)
    {
        draw_compass();
    }
}
