#include "salvage.as"

string Answers()
{
    return KeysOf("base:menu_select") + " " + Message::okay.upper + (Message::cancel == "" ? "" : "   " + KeysOf("base:menu_back") + " " + Message::cancel.upper);
}

void DrawMessage()
{
    bool  is_dark = Message::darkness > 0;
    float width   = Math::Minimum(Ui::width * 0.8, Ui::height * 0.95);
    float left    = (Ui::width - width) * 0.5;
    float u       = Unit();
    Ui::font = "cyberfall:font_label";
    float titled  = Message::title == "" ? 0 : Ui::line_height + u * 6;
    Ui::font = "cyberfall:font_speech";
    float said    = Ui::WrappedHeight(width - u * 40, Message::text);
    float asked   = Message::okay == "" ? 0 : Ui::line_height + u * 9;
    float height  = u * 32 + titled + said + asked;
    float row     = (Ui::height - height) * 0.5;
    if (!is_dark)
    {
        Panel(left, row, width, height, u * 5);
    }
    row += u * 16;
    if (titled > 0)
    {
        Ui::font = "cyberfall:font_label";
        GlowingCentered(Ui::width * 0.5, row, Message::title.upper, pink_text);
        Ui::font = "cyberfall:font_speech";
        row += titled;
    }
    row += Ui::Wrapped(left + u * 20 + Math::Maximum((width - u * 40 - Ui::TextWidth(Message::text)) * 0.5, 0), row, width - u * 40, Message::text, cactus) + u * 9;
    if (Message::is_waiting && asked > 0)
    {
        Ui::font = "cyberfall:font_page";
        GlowingCentered(Ui::width * 0.5, row, Answers(), pink_text);
        Ui::Help((Ui::width - Ui::TextWidth(Answers())) * 0.5, row, Answers(), pink_text, cactus);
        if (Message::cancel == "" && Input::IsClicked(left, (Ui::height - height) * 0.5, width, height))
        {
            Input::Press("base:menu_select");
        }
    }
}

void OnUpdate()
{
    if (Message::darkness > 0)
    {
        Ui::Rectangle(0, 0, Ui::width, Ui::height, Ui::Faded(0x000000ff, Message::darkness));
    }
    if (Message::is_readable && Message::text != "" && !Input::is_paused)
    {
        DrawMessage();
    }
}
