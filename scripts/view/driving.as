#include "../shared/oasis.as"

const float hint_seconds = 6;

float driven_for = 0;

void DrawHint(float above, Content::Action action, string words)
{
    string line = (Ui::Key(action) + " " + words).upper;
    float  x    = Ui::width * 0.98 - Ui::TextWidth(line);
    float  y    = Ui::height * 0.965 - Ui::line_height * 1.2 * above;
    Ui::Claim(x, y, Ui::TextWidth(line), Ui::line_height);
    Ui::Shadowed(x, y, line, Ui::Faded(cream, Math::Clamped(hint_seconds - driven_for, 0, 1)));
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
    if (driven_for < hint_seconds)
    {
        Ui::font = "cyberfall:font_page";
        DrawHint(5, "base:toggle_camera", "View");
        DrawHint(4, "base:switch_lights", "Lights");
        DrawHint(3, "base:horn", "Horn");
        DrawHint(2, "base:hand_brake", "Hand brake");
        DrawHint(1, "base:leave_vehicle", "Get out");
    }
}
