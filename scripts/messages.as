#include "salvage.as"

string Answers()
{
    return KeysOf("base:menu_select") + " " + message::okay.upper + (message::cancel == "" ? "" : "   " + KeysOf("base:menu_back") + " " + message::cancel.upper);
}

void DrawMessage()
{
    bool  is_dark = message::darkness > 0;
    float width   = math::minimum(ui::width * 0.8, ui::height * 0.95);
    float left    = (ui::width - width) * 0.5;
    float u       = Unit();
    ui::font = "cyberfall:font_label";
    float titled  = message::title == "" ? 0 : ui::line_height + u * 6;
    ui::font = "cyberfall:font_speech";
    float said    = ui::wrapped_height(width - u * 40, message::text);
    float asked   = message::okay == "" ? 0 : ui::line_height + u * 9;
    float height  = u * 32 + titled + said + asked;
    float row     = (ui::height - height) * 0.5;
    if (!is_dark)
    {
        Panel(left, row, width, height, u * 5);
    }
    row += u * 16;
    if (titled > 0)
    {
        ui::font = "cyberfall:font_label";
        GlowingCentered(ui::width * 0.5, row, message::title.upper, pink_text);
        ui::font = "cyberfall:font_speech";
        row += titled;
    }
    row += ui::wrapped(left + u * 20 + math::maximum((width - u * 40 - ui::text_width(message::text)) * 0.5, 0), row, width - u * 40, message::text, cactus) + u * 9;
    if (message::is_waiting && asked > 0)
    {
        ui::font = "cyberfall:font_page";
        GlowingCentered(ui::width * 0.5, row, Answers(), pink_text);
        ui::help((ui::width - ui::text_width(Answers())) * 0.5, row, Answers(), pink_text, cactus);
        if (message::cancel == "" && input::is_clicked(left, (ui::height - height) * 0.5, width, height))
        {
            input::press("base:menu_select");
        }
    }
}

void on_update()
{
    if (message::darkness > 0)
    {
        ui::rectangle(0, 0, ui::width, ui::height, ui::faded(0x000000ff, message::darkness));
    }
    if (message::is_readable && message::text != "" && !input::is_paused)
    {
        DrawMessage();
    }
}
