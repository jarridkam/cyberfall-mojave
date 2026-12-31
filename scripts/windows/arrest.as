#include "../shared/oasis.as"

const uint  choice_count = 3;
const float quiet_for    = 0.6;

uint  chosen   = 0;
bool  was_open = false;
float open_for = 0;

bool IsPossible(uint index)
{
    return index != 0 || Law::can_pay;
}

string LabelOf(uint index)
{
    return index == 0 ? "Pay " + Law::fine + " " + Trade::money.name + (Law::can_pay ? "" : " (you have " + Trade::Coins(player) + ")")
         : index == 1 ? "Serve " + Law::days + (Law::days == 1 ? " day" : " days") + " instead"
         : Law::is_serious ? "Refuse and fight" : "Not now";
}

void Answer(uint index)
{
    if (!IsPossible(index))
    {
        return;
    }
    Sound::Play("sound:confirm");
    if (index == 0)
    {
        Law::Pay();
    }
    else if (index == 1)
    {
        Law::Serve();
    }
    else
    {
        Law::Refuse();
    }
}

void OnActionPressed(Content::Action action)
{
    if (!Law::is_open || open_for < quiet_for)
    {
        return;
    }
    if (action == "base:menu_select")
    {
        Answer(chosen);
    }
    else if (action == "base:menu_back" && !Law::is_serious)
    {
        Law::Refuse();
    }
    else if (action == "base:menu_up" || action == "base:menu_down")
    {
        Sound::Play("sound:tick");
        chosen = (chosen + (action == "base:menu_down" ? 1 : choice_count - 1)) % choice_count;
    }
    for (uint slot = 1; slot <= choice_count; slot++)
    {
        if (action == "base:quickslot" + slot)
        {
            Answer(slot - 1);
            return;
        }
    }
}

string Demand()
{
    return Law::keeper.name + " wants " + Law::fine + " " + Trade::money.name + " from you. Whatever you stole here is handed over as well."
         + (Law::is_serious ? " Refuse, and it comes to a fight." : "");
}

void OnUpdate(float seconds)
{
    if (Law::is_open && !was_open)
    {
        chosen = Law::can_pay ? 0 : 1;
    }
    was_open = Law::is_open;
    clock   += seconds;
    open_for = was_open ? open_for + seconds : 0;
    if (!was_open)
    {
        return;
    }
    float u     = Unit();
    float width = Math::Minimum(Ui::width * 0.8, Ui::height * 1.05);
    float left  = (Ui::width - width) * 0.5;
    float inner = u * 13;
    Ui::font = "cyberfall:font_speech";
    float said  = Ui::WrappedHeight(width - inner * 2, Demand());
    Ui::font = "cyberfall:font_reply";
    float tall  = Ui::line_height * 1.6;
    Ui::font = "cyberfall:font_label";
    float height = said + Ui::line_height + (tall + u * 1.8) * choice_count + inner * 2 + u * 28;
    float row    = Ui::height * 0.95 - height;
    bool  answers = false;
    Popup(left, row, width, height);
    row += inner;
    Ui::Text(left + inner, row, Law::officer.name.upper, rose);
    row += Ui::line_height + u * 4;
    Ui::font = "cyberfall:font_speech";
    row += Ui::Wrapped(left + inner, row, width - inner * 2, Demand(), cream) + u * 7;
    for (uint index = 0; index < choice_count; index++)
    {
        if (Input::IsOver(left + inner, row, width - inner * 2, tall))
        {
            chosen = index;
        }
        if (open_for >= quiet_for && Input::IsClicked(left + inner, row, width - inner * 2, tall))
        {
            chosen  = index;
            answers = true;
        }
        bool live = index == chosen && IsPossible(index);
        Ui::Cut(left + inner, row, width - inner * 2, tall, u * 2, live ? cyan_deep : espresso_low);
        Ui::Outline(left + inner, row, width - inner * 2, tall, u * 2, Hair() * 1.2, live ? cyan : IsPossible(index) ? copper : switched_off);
        Ui::font = "cyberfall:font_reply";
        Ui::Text(left + inner + u * 7, row + (tall - Ui::line_height) * 0.5, "[" + (index + 1) + "] " + LabelOf(index), !IsPossible(index) ? switched_off : live ? 0xffffffff : cream);
        row += tall + u * 1.8;
    }
    Ui::font = "cyberfall:font_page";
    Ui::Text(left + inner, row + u * 3, KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " OR 1-3 SELECT", rose);
    if (answers)
    {
        Answer(chosen);
    }
}
