#include "../shared/oasis.as"

const float hint_seconds = 4;

float climbed_for = 0;

void DrawHint(float above, Content::Action action, string words)
{
    string line = (Ui::Key(action) + " " + words).upper;
    float  x    = Ui::width * 0.98 - Ui::TextWidth(line);
    float  y    = Ui::height * 0.965 - Ui::line_height * 1.2 * above;
    Ui::Claim(x, y, Ui::TextWidth(line), Ui::line_height);
    Ui::Shadowed(x, y, line, Ui::Faded(cream, Math::Clamped(hint_seconds - climbed_for, 0, 1)));
}

void OnUpdate(float seconds)
{
    climbed_for = Player::is_climbing ? climbed_for + seconds : 0;
    if (!Player::is_climbing || IsBusy())
    {
        return;
    }
    Ui::font = "cyberfall:font_page";
    if (Player::is_slipping)
    {
        Ui::Shadowed((Ui::width - Ui::TextWidth("SLIPPING")) * 0.5, Ui::height * 0.54, "SLIPPING", amber);
    }
    if (climbed_for < hint_seconds)
    {
        DrawHint(2, "base:jump", "Jump off");
        DrawHint(1, "base:crouch", "Let go");
    }
}
