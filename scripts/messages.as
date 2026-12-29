#include "salvage.as"

string answers()
{
    return keys_of("base:menu_select") + " " + message::okay.upper + (message::cancel == "" ? "" : "   " + keys_of("base:menu_back") + " " + message::cancel.upper);
}

void draw_message()
{
    bool  is_dark = message::darkness > 0;
    float width   = math::minimum(ui::width * 0.8, ui::height * 0.95);
    float left    = (ui::width - width) * 0.5;
    float u       = unit();
    ui::font = "cyberfall:font_label";
    float titled  = message::title == "" ? 0 : ui::line_height + u * 6;
    ui::font = "cyberfall:font_speech";
    float said    = ui::wrapped_height(width - u * 40, message::text);
    float asked   = message::okay == "" ? 0 : ui::line_height + u * 9;
    float height  = u * 32 + titled + said + asked;
    float row     = (ui::height - height) * 0.5;
    if (!is_dark)
    {
        panel(left, row, width, height, u * 5);
    }
    row += u * 16;
    if (titled > 0)
    {
        ui::font = "cyberfall:font_label";
        glowing_centered(ui::width * 0.5, row, message::title.upper, pink_text);
        ui::font = "cyberfall:font_speech";
        row += titled;
    }
    row += ui::wrapped(left + u * 20 + math::maximum((width - u * 40 - ui::text_width(message::text)) * 0.5, 0), row, width - u * 40, message::text, cactus) + u * 9;
    if (message::is_waiting && asked > 0)
    {
        ui::font = "cyberfall:font_page";
        glowing_centered(ui::width * 0.5, row, answers(), pink_text);
        ui::help((ui::width - ui::text_width(answers())) * 0.5, row, answers(), pink_text, cactus);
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
        draw_message();
    }
}
