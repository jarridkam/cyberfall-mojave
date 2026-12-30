#include "salvage.as"

const uint most_rows = 12;

bool was_open = false;
uint chosen   = 0;
uint first    = 0;

void Go(uint floor)
{
    Sound::Play("sound:confirm");
    Lift::Ride(floor);
}

void OnActionPressed(Content::Action action)
{
    if (!Lift::is_open || !was_open)
    {
        return;
    }
    if (action == "base:menu_up" || action == "base:menu_down")
    {
        chosen = (chosen + (action == "base:menu_up" ? 1 : Lift::count - 1)) % Lift::count;
        Sound::Play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        Go(chosen);
    }
}

void OnUpdate(float seconds)
{
    if (Lift::is_open && !was_open)
    {
        chosen = Lift::current + 1 < Lift::count ? Lift::current + 1 : 0;
    }
    was_open = Lift::is_open;
    clock   += seconds;
    if (!was_open)
    {
        return;
    }
    TurnWheel();
    float u     = Unit();
    float inner = u * 13;
    float width = u * 150;
    Ui::font = "cyberfall:font_page";
    uint  rows   = uint(Math::Minimum(Lift::count, most_rows));
    float height = rows * RowHeight() + inner * 2 + u * 34;
    float left   = (Ui::width - width) * 0.5;
    float top    = (Ui::height - height) * 0.5;
    lit = 0;
    Panel(left, top, width, height, u * 5);
    Lamp(left + u * 1.5, top + height * 0.5, u * 1.6, u * 9);
    float row = Heading(left + inner, top + inner, width - inner * 2, Lift::thing.name);
    first = FirstRow(first, Lift::count - 1 - chosen, Lift::count, rows);
    for (uint line = 0; line < rows; line++)
    {
        uint floor = Lift::count - 1 - first - line;
        if (ListRow(left + inner, row, width - inner * 2, Lift::Name(floor), floor == Lift::current ? "HERE" : Lift::IsLocked(floor) ? "LOCKED" : "", floor == chosen))
        {
            chosen = floor;
            Go(floor);
            return;
        }
        row += RowHeight();
    }
    Ui::Text(left + inner, top + height - inner - Ui::line_height * 0.5, KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " GO", pink_text_dim);
}
