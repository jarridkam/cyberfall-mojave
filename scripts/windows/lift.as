#include "../shared/oasis.as"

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

void DrawFloor(float x, float y, float width, float height)
{
    string words = Lift::Name(Lift::current).upper;
    Ui::font = "cyberfall:segment_words";
    float  cell  = Ui::TextWidth("8");
    uint   count = uint(Math::Floor((width - Unit() * 8) / cell));
    words = words.Part(0, count);
    while (words.length < count)
    {
        words = words.length % 2 == 0 ? words + " " : " " + words;
    }
    Ui::Cut(x, y, width, height, Unit() * 2, 0x0a0302ff);
    Ui::Outline(x, y, width, height, Unit() * 2, Hair(), copper_muted);
    Ui::Text(x + (width - Ui::TextWidth(words)) * 0.5, y + (height - Ui::line_height) * 0.5, words, 0xff5947ff);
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
    Ui::font = "cyberfall:segment_words";
    float shown  = Ui::line_height + u * 14;
    float height = rows * LineTall() + inner * 2 + u * 34 + shown;
    float left   = (Ui::width - width) * 0.5;
    float top    = (Ui::height - height) * 0.5;
    Popup(left, top, width, height);
    DrawFloor(left + inner, top + inner, width - inner * 2, shown - u * 6);
    float row = Head(left + inner, top + inner + shown, width - inner * 2, Lift::thing.name);
    first = FirstRow(first, Lift::count - 1 - chosen, Lift::count, rows);
    for (uint line = 0; line < rows; line++)
    {
        uint floor = Lift::count - 1 - first - line;
        if (Line(left + inner, row, width - inner * 2, "", Lift::Name(floor), "", floor == Lift::current ? "HERE" : Lift::IsLocked(floor) ? "LOCKED" : "", floor == chosen))
        {
            chosen = floor;
            Go(floor);
            return;
        }
        row += LineTall();
    }
    Ui::font = "cyberfall:font_small";
    Ui::Text(left + inner, top + height - inner - Ui::line_height * 0.5, KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " GO", rose);
}
