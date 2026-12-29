#include "salvage.as"

const float hint_seconds = 6;

float driven_for = 0;

void draw_hint(float place, content::action action, string words)
{
    string line = (ui::key(action) + " " + words).upper;
    ui::shadowed(ui::width * 0.98 - ui::text_width(line), place, line, ui::faded(pink_pale, math::clamped(hint_seconds - driven_for, 0, 1)));
}

string speed_shown()
{
    return "" + int(math::absolute(player::vehicle_speed) * (content::vehicle_rules("base:vehicles").miles ? 2.237 : 3.6) + 0.5);
}

void on_update(float seconds)
{
    if (!player::vehicle.exists)
    {
        driven_for = 0;
        return;
    }
    if (input::is_paused || input::menu_open || dialogue::is_active || player.is_down)
    {
        return;
    }
    driven_for += seconds;
    string unit_shown = content::vehicle_rules("base:vehicles").miles ? " MPH" : " KM/H";
    ui::font = "cyberfall:font_page";
    float edge = ui::width * 0.98 - ui::text_width(unit_shown);
    ui::shadowed(edge, ui::height * 0.965 - ui::line_height, unit_shown, pink_pale);
    if (driven_for < hint_seconds)
    {
        draw_hint(ui::height * 0.965 - ui::height * 0.075 - ui::line_height * 6.0, "base:toggle_camera", "View");
        draw_hint(ui::height * 0.965 - ui::height * 0.075 - ui::line_height * 4.8, "base:switch_lights", "Lights");
        draw_hint(ui::height * 0.965 - ui::height * 0.075 - ui::line_height * 3.6, "base:horn", "Horn");
        draw_hint(ui::height * 0.965 - ui::height * 0.075 - ui::line_height * 2.4, "base:hand_brake", "Hand brake");
        draw_hint(ui::height * 0.965 - ui::height * 0.075 - ui::line_height * 1.2, "base:leave_vehicle", "Get out");
    }
    ui::font = "cyberfall:font_menu";
    glowing(edge - ui::text_width(speed_shown()), ui::height * 0.968 - ui::line_height, speed_shown(), cactus);
}
