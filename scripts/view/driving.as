#include "../shared/oasis.as"

const float hint_seconds = 6;
const float name_seconds = 4.5;

float  driven_for = 0;
Object driven;

void DrawHint(float above, Content::Action action, string words)
{
    string line = (Ui::Key(action) + " " + words).upper;
    float  x    = Ui::width * 0.98 - Ui::TextWidth(line);
    float  y    = Ui::height * 0.965 - Ui::line_height * 1.2 * above;
    Ui::Claim(x, y, Ui::TextWidth(line), Ui::line_height);
    Ui::Shadowed(x, y, line, Ui::Faded(cream, Math::Clamped(hint_seconds - driven_for, 0, 1)));
}

void DrawName()
{
    Ui::font = "cyberfall:car_name";
    string name  = Player::vehicle.name;
    float  x     = Ui::width * 0.98 - Ui::TextWidth(name);
    float  y     = Ui::height * 0.965 - Ui::line_height;
    float  shown = Math::Clamped(driven_for * 3, 0, 1) * Math::Clamped(name_seconds - driven_for, 0, 1);
    float  edge  = Ui::line_height * 0.045;
    Ui::Claim(x, y, Ui::TextWidth(name), Ui::line_height);
    Ui::Text(x - edge, y, name, Ui::Faded(0x000000ff, shown));
    Ui::Text(x + edge, y, name, Ui::Faded(0x000000ff, shown));
    Ui::Text(x, y - edge, name, Ui::Faded(0x000000ff, shown));
    Ui::Text(x + edge * 2, y + edge * 2, name, Ui::Faded(0x000000ff, shown));
    Ui::Text(x, y, name, Ui::Faded(amber, shown));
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
    if (Player::vehicle != driven)
    {
        driven     = Player::vehicle;
        driven_for = 0;
    }
    driven_for += seconds;
    if (driven_for < name_seconds)
    {
        DrawName();
    }
    if (driven_for < hint_seconds)
    {
        Ui::font = "cyberfall:font_page";
        DrawHint(9, "base:toggle_camera", "View");
        DrawHint(8, "base:switch_lights", "Lights");
        DrawHint(7, "base:horn", "Horn");
        DrawHint(6, "base:hand_brake", "Hand brake");
        DrawHint(5, "base:leave_vehicle", "Get out");
    }
}
