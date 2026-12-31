#include "oasis.as"

const float hint_seconds = 6;

float driven_for = 0;

void DrawHint(float place, Content::Action action, string words)
{
    string line = (Ui::Key(action) + " " + words).upper;
    Ui::Shadowed(Ui::width * 0.98 - Ui::TextWidth(line), place, line, Ui::Faded(cream, Math::Clamped(hint_seconds - driven_for, 0, 1)));
}

string SpeedShown()
{
    return "" + int(Math::Absolute(Player::vehicle_speed) * (Content::VehicleRules("base:vehicles").miles ? 2.237 : 3.6) + 0.5);
}

void OnUpdate(float seconds)
{
    if (!Player::vehicle.exists)
    {
        driven_for = 0;
        return;
    }
    if (IsBusy())
    {
        return;
    }
    driven_for += seconds;
    string unit_shown = Content::VehicleRules("base:vehicles").miles ? "MPH" : "KM/H";
    float  u          = Unit();
    float  width      = Ui::height * 0.2;
    float  height     = Ui::height * 0.075;
    float  x          = Ui::width * 0.978 - width;
    float  y          = Ui::height * 0.965 - height;
    Chip(x, y, width, height);
    Ui::font = "cyberfall:font_page";
    TextRight(x + width - u * 7, y + (height - Ui::line_height) * 0.5 + u * 2, unit_shown, cream);
    float edge = x + width - u * 12 - Ui::TextWidth(unit_shown);
    if (driven_for < hint_seconds)
    {
        DrawHint(Ui::height * 0.965 - Ui::height * 0.075 - Ui::line_height * 6.0, "base:toggle_camera", "View");
        DrawHint(Ui::height * 0.965 - Ui::height * 0.075 - Ui::line_height * 4.8, "base:switch_lights", "Lights");
        DrawHint(Ui::height * 0.965 - Ui::height * 0.075 - Ui::line_height * 3.6, "base:horn", "Horn");
        DrawHint(Ui::height * 0.965 - Ui::height * 0.075 - Ui::line_height * 2.4, "base:hand_brake", "Hand brake");
        DrawHint(Ui::height * 0.965 - Ui::height * 0.075 - Ui::line_height * 1.2, "base:leave_vehicle", "Get out");
    }
    Ui::font = "cyberfall:number_big";
    Digits(edge, y + (height - Ui::line_height) * 0.5, Padded(Text::Whole(SpeedShown()), 3), amber);
}
