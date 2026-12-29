#include "salvage.as"

const uint  choice_count = 3;
const float quiet_for    = 0.6;

uint  chosen   = 0;
bool  was_open = false;
float open_for = 0;

bool IsPossible(uint index)
{
    return index != 0 || law::can_pay;
}

string LabelOf(uint index)
{
    return index == 0 ? "Pay " + law::fine + " " + trade::money.name + (law::can_pay ? "" : " (you have " + trade::coins(player) + ")")
         : index == 1 ? "Serve " + law::days + (law::days == 1 ? " day" : " days") + " instead"
         : law::is_serious ? "Refuse and fight" : "Not now";
}

void Answer(uint index)
{
    if (!IsPossible(index))
    {
        return;
    }
    sound::play("sound:confirm");
    if (index == 0)
    {
        law::pay();
    }
    else if (index == 1)
    {
        law::serve();
    }
    else
    {
        law::refuse();
    }
}

void on_action_pressed(content::action action)
{
    if (!law::is_open || open_for < quiet_for)
    {
        return;
    }
    if (action == "base:menu_select")
    {
        Answer(chosen);
    }
    else if (action == "base:menu_back" && !law::is_serious)
    {
        law::refuse();
    }
    else if (action == "base:menu_up" || action == "base:menu_down")
    {
        sound::play("sound:tick");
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
    return law::keeper.name + " wants " + law::fine + " " + trade::money.name + " from you. Whatever you stole here is handed over as well."
         + (law::is_serious ? " Refuse, and it comes to a fight." : "");
}

void on_update(float seconds)
{
    if (law::is_open && !was_open)
    {
        chosen = law::can_pay ? 0 : 1;
    }
    was_open = law::is_open;
    clock   += seconds;
    open_for = was_open ? open_for + seconds : 0;
    if (!was_open)
    {
        return;
    }
    float u     = Unit();
    float width = math::minimum(ui::width * 0.8, ui::height * 1.05);
    float left  = (ui::width - width) * 0.5;
    float inner = u * 13;
    ui::font = "cyberfall:font_speech";
    float said  = ui::wrapped_height(width - inner * 2, Demand());
    ui::font = "cyberfall:font_reply";
    float tall  = ui::line_height * 1.6;
    ui::font = "cyberfall:font_label";
    float height = said + ui::line_height + (tall + u * 1.8) * choice_count + inner * 2 + u * 28;
    float row    = ui::height * 0.95 - height;
    bool  answers = false;
    lit = 0;
    Panel(left, row, width, height, u * 5);
    Lamp(left + u * 1.5, row + height * 0.5, u * 1.6, u * 9);
    row += inner;
    Glowing(left + inner, row, law::officer.name.upper, pink_text);
    row += ui::line_height + u * 4;
    ui::font = "cyberfall:font_speech";
    row += GlowingWrapped(left + inner, row, width - inner * 2, Demand(), cactus) + u * 7;
    for (uint index = 0; index < choice_count; index++)
    {
        if (input::is_over(left + inner, row, width - inner * 2, tall))
        {
            chosen = index;
        }
        if (open_for >= quiet_for && input::is_clicked(left + inner, row, width - inner * 2, tall))
        {
            chosen  = index;
            answers = true;
        }
        bool live = index == chosen && IsPossible(index);
        Slot(left + inner, row, width - inner * 2, tall, live, !IsPossible(index));
        ui::font = "cyberfall:font_reply";
        ui::text(left + inner + u * 14, row + (tall - ui::line_height) * 0.5, "[" + (index + 1) + "] " + LabelOf(index), !IsPossible(index) ? shut_grey : live ? cactus : pink_pale);
        row += tall + u * 1.8;
    }
    ui::font = "cyberfall:font_page";
    ui::text(left + inner, row + u * 3, KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " OR 1-3 SELECT", pink_text_dim);
    if (answers)
    {
        Answer(chosen);
    }
}
