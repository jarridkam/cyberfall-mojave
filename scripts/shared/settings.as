#include "oasis.as"

string page           = "";
bool   shows_settings = false;
bool   asks_to_leave  = false;
uint   chosen         = 0;
uint   answer         = 1;
float  last_x         = 0;
float  last_y         = 0;

bool HasOptionsOpen()
{
    return shows_settings || asks_to_leave;
}

void CloseOptions()
{
    shows_settings = false;
    asks_to_leave  = false;
    last_x         = Input::pointer_x;
    last_y         = Input::pointer_y;
}

void OpenSettings()
{
    shows_settings = true;
    page           = "";
    chosen         = 0;
}

void AskToLeave()
{
    asks_to_leave = true;
    answer        = 1;
}

uint RowTotal()
{
    return page == "" ? Setting::page_count : Setting::Count(page);
}

string RowName(uint index)
{
    return page == "" ? Setting::Page(index).upper : Setting::At(page, index).name.upper;
}

void ChangeRow(uint index, int way)
{
    if (page != "")
    {
        Setting::Step(Setting::At(page, index), way);
        return;
    }
    page   = Setting::Page(index);
    chosen = 0;
}

void AnswerLeaving(uint index)
{
    asks_to_leave = false;
    if (index == 0)
    {
        Game::Quit();
    }
}

float ListLeft()
{
    return Ui::width * 0.075;
}

float ListTop()
{
    return Ui::height * 0.23;
}

float ListWide()
{
    return shows_settings && page != "" ? Math::Minimum(Ui::width * 0.6, Ui::height * 1.05) : Math::Minimum(Ui::width * 0.28, Ui::height * 0.48);
}

float ListStep()
{
    return shows_settings && page != "" ? Ui::height * 0.062 : Ui::height * 0.082;
}

int PointedRow()
{
    float row = (Input::pointer_y - ListTop()) / ListStep() - (asks_to_leave ? 1 : 0);
    return Input::pointer_x < ListLeft() || Input::pointer_x > ListLeft() + ListWide() || row < 0 ? -1 : int(Math::Floor(row));
}

void DrawEntry(float y, string words, bool possible, bool live)
{
    float u    = Unit();
    float tall = ListStep() - u * 5;
    Ui::font = "cyberfall:heading";
    Ui::Cut(ListLeft(), y, ListWide(), tall, u * 3, live && possible ? lime : espresso_low);
    Ui::Outline(ListLeft(), y, ListWide(), tall, u * 3, Hair() * 1.3, !possible ? switched_off : live ? lime : copper);
    Ui::Text(ListLeft() + u * 9, y + (tall - Ui::line_height) * 0.5, words, !possible ? switched_off : live ? ink : 0xe2b8e6ff);
}

void DrawSetting(uint index, float y, bool live)
{
    Content::Setting shown  = Setting::At(page, index);
    float            u      = Unit();
    float            tall   = ListStep() - u * 2;
    float            width  = ListWide() * 0.46;
    float            x      = ListLeft() + ListWide() - width;
    float            middle = y + tall * 0.5;
    Ui::font = "cyberfall:font_mid";
    if (live)
    {
        Ui::Cut(ListLeft(), y, ListWide(), tall, u * 2, cyan_deep);
        Ui::Outline(ListLeft(), y, ListWide(), tall, u * 2, Hair() * 1.2, cyan);
    }
    Ui::Text(ListLeft() + u * 6, middle - Ui::line_height * 0.5, Fitted(RowName(index), ListWide() - width - u * 10), live ? 0xffffffff : cream);
    for (int side = -1; side <= 1; side += 2)
    {
        float tip = side < 0 ? x + u * 3 : x + width - u * 7;
        Ui::Line(tip - side * u * 3, middle - u * 4, tip, middle, Hair() * 1.6, live ? cyan : copper);
        Ui::Line(tip, middle, tip - side * u * 3, middle + u * 4, Hair() * 1.6, live ? cyan : copper);
    }
    if (shown.on == "")
    {
        Bar(x + u * 11, middle - u * 3.5, width * 0.52, u * 7, Setting::Share(shown), live ? cyan : lime);
    }
    TextRight(x + width - u * 14, middle - Ui::line_height * 0.5, Setting::Shown(shown).upper, live ? cyan : lime);
}

void LeaveOption()
{
    if (shows_settings && page != "")
    {
        page   = "";
        chosen = 0;
        return;
    }
    CloseOptions();
}

void ClickOption()
{
    int row = PointedRow();
    if (row < 0)
    {
        return;
    }
    if (asks_to_leave && row < 2)
    {
        AnswerLeaving(uint(row));
    }
    else if (shows_settings && row < int(RowTotal()))
    {
        chosen = uint(row);
        ChangeRow(chosen, Input::pointer_x < ListLeft() + ListWide() * 0.7 ? -1 : 1);
        Sound::Play("sound:tick");
    }
    else if (shows_settings && row == int(RowTotal()))
    {
        LeaveOption();
    }
}

void OptionAction(Content::Action action)
{
    bool down     = action == "base:menu_down";
    bool sideways = action == "base:menu_left" || action == "base:menu_right";
    if (action == "base:menu_back")
    {
        LeaveOption();
    }
    else if (action == "base:menu_click")
    {
        ClickOption();
    }
    else if (asks_to_leave && (down || sideways || action == "base:menu_up"))
    {
        answer = 1 - answer;
    }
    else if (asks_to_leave && action == "base:menu_select")
    {
        AnswerLeaving(answer);
    }
    else if (asks_to_leave)
    {
        return;
    }
    else if (down || action == "base:menu_up")
    {
        chosen = (chosen + (down ? 1 : RowTotal())) % (RowTotal() + 1);
        Sound::Play("sound:tick");
    }
    else if (chosen == RowTotal() && action == "base:menu_select")
    {
        LeaveOption();
    }
    else if (chosen < RowTotal() && (sideways && page != "" || action == "base:menu_select"))
    {
        ChangeRow(chosen, action == "base:menu_left" ? -1 : 1);
        Sound::Play("sound:tick");
    }
}

bool HasPointerMoved()
{
    if (Input::pointer_x == last_x && Input::pointer_y == last_y)
    {
        return false;
    }
    last_x = Input::pointer_x;
    last_y = Input::pointer_y;
    return PointedRow() >= 0;
}

void FollowPointerInOptions()
{
    if (!HasPointerMoved())
    {
        return;
    }
    if (asks_to_leave && PointedRow() < 2)
    {
        answer = uint(PointedRow());
    }
    else if (shows_settings && PointedRow() <= int(RowTotal()))
    {
        chosen = uint(PointedRow());
    }
}

void OptionFrames(string title, float rows, string help)
{
    float u = Unit();
    Veil(0.6);
    Frame(ListLeft() - u * 14, ListTop() - u * 14, ListWide() + u * 28, ListStep() * rows + u * 24);
    Frame(ListLeft() - u * 18, Ui::height * 0.08, Math::Minimum(Ui::width * 0.36, Ui::height * 0.62), Ui::height * 0.1);
    for (uint bar = 0; bar < 2; bar++)
    {
        Ui::Rectangle(ListLeft() - u * 6 + bar * u * 5, Ui::height * 0.08 + u * 13, u * 2.6, Ui::height * 0.1 - u * 26, rose);
    }
    Ui::font = "cyberfall:heading_big";
    Ui::Text(ListLeft() + u * 10, Ui::height * 0.13 - Ui::line_height * 0.5, title, rose);
    Frame(ListLeft() - u * 18, Ui::height * 0.907, Ui::width - (ListLeft() - u * 18) * 2, Ui::height * 0.055);
    Ui::font = "cyberfall:font_small";
    Ui::Text(ListLeft() - u * 8, Ui::height * 0.9345 - Ui::line_height * 0.5, "CYBERFALL", lime);
    TextRight(Ui::width - ListLeft() + u * 8, Ui::height * 0.9345 - Ui::line_height * 0.5, help, rose);
}

void DrawOptions()
{
    float u    = Unit();
    float step = ListStep();
    float top  = ListTop();
    if (shows_settings)
    {
        OptionFrames(page == "" ? "SETTINGS" : "SETTINGS / " + page.upper, RowTotal() + 1, KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_left", "base:menu_right") + " CHANGE   " + KeysOf("base:menu_back") + " BACK");
        for (uint index = 0; index < RowTotal(); index++)
        {
            if (page == "")
            {
                DrawEntry(top + index * step, RowName(index), true, index == chosen);
            }
            else
            {
                DrawSetting(index, top + index * step, index == chosen);
            }
        }
        DrawEntry(top + RowTotal() * step, "BACK", true, chosen == RowTotal());
        return;
    }
    OptionFrames("QUIT", 3, KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_select") + " CONFIRM   " + KeysOf("base:menu_back") + " BACK");
    Ui::font = "cyberfall:font_mid";
    Ui::Text(ListLeft() + u * 4, top + (step - u * 5 - Ui::line_height) * 0.5, "Leave the game?", cream);
    DrawEntry(top + step, "YES", true, answer == 0);
    DrawEntry(top + step * 2, "NO", true, answer == 1);
}
