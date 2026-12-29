#include "salvage.as"

const uint  walking     = 0;
const uint  interacting = 1;
const uint  pages       = 2;
const uint  map         = 3;
const uint  saving      = 4;
const uint  all_steps   = 5;
const float longest     = 14;
const float pause       = 1.5;

float shown_for = -4;
bool  is_done   = false;

uint Step()
{
    return uint(Quest::Fact("cyberfall:first_steps"));
}

string Words(uint step)
{
    return step == walking     ? Ui::Key("base:move_forward") + Ui::Key("base:move_left") + Ui::Key("base:move_back") + Ui::Key("base:move_right") + " WALK   " + Ui::Key("base:run") + " RUN"
         : step == interacting ? Ui::Key("base:interact") + " TALK, OPEN, TAKE, USE WHAT YOU LOOK AT"
         : step == pages       ? Ui::Key("base:inventory") + " ITEMS   " + Ui::Key("base:journal") + " QUESTS   " + Ui::Key("base:character_sheet") + " SKILLS"
         : step == map         ? Ui::Key("base:map") + " MAP"
         :                       Ui::Key("base:quicksave") + " SAVE   " + Ui::Key("base:quickload") + " LOAD";
}

void OnActionPressed(Content::Action action)
{
    uint step = Step();
    is_done = is_done || (shown_for > 0
        && ((step == walking     && action == "base:move_forward")
        ||  (step == interacting && action == "base:interact")
        ||  (step == pages       && (action == "base:inventory" || action == "base:journal" || action == "base:character_sheet"))
        ||  (step == map         && action == "base:map")
        ||  (step == saving      && action == "base:quicksave")));
}

void OnUpdate(float seconds)
{
    if (Step() >= all_steps || Input::is_paused || Input::menu_open || Dialogue::is_active || player.is_down || Player::vehicle.exists)
    {
        return;
    }
    shown_for += seconds;
    if (shown_for > longest || (is_done && shown_for > 2))
    {
        Quest::SetFact("cyberfall:first_steps", Step() + 1);
        shown_for = -pause;
        is_done   = false;
        return;
    }
    if (shown_for < 0)
    {
        return;
    }
    float shown = Math::Clamped(Math::Minimum(shown_for / 0.3, (longest - shown_for) / 0.6), 0, 1);
    Ui::font = "cyberfall:font_mid";
    string words = Words(Step());
    float  half  = Ui::TextWidth(words) * 0.5 + Unit() * 8;
    float  y     = Ui::height * 0.885;
    Ui::Rounded(Ui::width * 0.5 - half, y - Unit() * 3, half * 2, Ui::line_height + Unit() * 6, 6, 1, Ui::Faded(0x000000a0, shown));
    Ui::Centered(Ui::width * 0.5, y, words, Ui::Faded(is_done ? green : cactus, shown));
}
