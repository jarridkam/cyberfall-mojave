#include "salvage.as"

const uint brass     = 0x292129ff;
const uint dark_edge = 0xa84585ff;
const uint plug      = 0x524538ff;
const uint rim       = 0x998059ff;
const uint keyway    = 0x0d0a0aff;
const uint clean     = 0xd9d9e6ff;
const uint tension   = 0xbfbfccff;

const double full_turn   = 90;
const double pin_spacing = 7.5;

bool           picking = false;
bool           armed   = false;
bool           pressed = false;
double         angle   = 0;
double         turned  = 0;
double         wear    = 0;
bool           strains = false;
Object         target;
Sound::Playing straining;

string TitleOf(int64 level)
{
    Content::LockGrade found;
    foreach (auto grade : Content::every_lock_grade)
    {
        bool fits = grade.below > level;
        found = !found.exists || (found.below > level ? fits && grade.below < found.below : grade.below > found.below) ? grade : found;
    }
    return found.name;
}

int64 SkillNow()
{
    return Skill::Value(player.lockpicking.skill);
}

int64 PicksLeft()
{
    return player.items.Count(player.lockpicking.tool);
}

void BeginPicking(Object thing)
{
    picking              = true;
    armed                = false;
    pressed              = false;
    strains              = false;
    target               = thing;
    angle                = 0;
    turned               = 0;
    wear                 = player.lockpicking.wear;
    Input::menu_open     = true;
    Input::hides_pointer = true;
}

void StopPicking()
{
    picking          = false;
    Input::menu_open = false;
    if (player.lockpicking.exists)
    {
        player.lockpicking.wear = wear;
    }
}

bool OnPick(Part::Lock lock, Object actor)
{
    if (actor != player || Input::menu_open)
    {
        return false;
    }
    BeginPicking(lock);
    return true;
}

void OnPickBroken()
{
    Ui::Notify(PicksLeft() == 0 ? "Your last lockpick broke" : "Your lockpick broke");
}

void OnSceneOpened()
{
    if (picking)
    {
        StopPicking();
    }
}

void OnActionPressed(Content::Action action)
{
    if (picking && action == "base:menu_back")
    {
        StopPicking();
    }
    else if (picking && action == "base:menu_select")
    {
        armed = true;
    }
}

double SweetWidth(int64 level)
{
    return player.lockpicking.sweet_width * Math::Power(2, -level / player.lockpicking.sweet_halving);
}

double PartialWidth(int64 level)
{
    return Math::Clamped((player.lockpicking.partial_width - player.lockpicking.partial_loss * level) * (0.775 + 0.015 * SkillNow()), 0.1, 180);
}

double SweetSpot(int64 level)
{
    return (target.Random("lock spot") * 2 - 1) * (full_turn - SweetWidth(level) * 0.5);
}

double TurningLimit(int64 level)
{
    double outside = Math::Maximum(Math::Absolute(angle - SweetSpot(level)) - SweetWidth(level) * 0.5, 0);
    return full_turn * Math::Clamped(1 - outside / PartialWidth(level), 0, 1);
}

void BreakPick()
{
    armed  = false;
    angle  = 0;
    turned = 0;
    wear   = 0;
    Event::Send("base:pick_broken", target, player);
    if (player.items.Remove(player.lockpicking.tool) == 0 || PicksLeft() == 0)
    {
        StopPicking();
    }
}

void Turn(Part::Lock lock, float seconds)
{
    double limit = TurningLimit(lock.level);
    turned  = Math::Clamped(turned + player.lockpicking.turn_speed * seconds, 0, limit);
    strains = false;
    if (turned >= full_turn)
    {
        StopPicking();
        Event::Send("base:picked", target, player);
    }
    else if (turned >= limit)
    {
        strains = true;
        wear   += seconds / Math::Maximum(player.lockpicking.strain_seconds + player.lockpicking.strain_per_skill * SkillNow(), 0.01) / Math::Maximum(1 + Player::Bonus("bonus:steady_picks"), 0.1);
        if (!straining.exists)
        {
            straining = Sound::Play("sound:lock_strain", target);
        }
        if (wear >= 1)
        {
            BreakPick();
        }
    }
}

void Release(float seconds)
{
    strains = false;
    turned  = Math::Maximum(turned - player.lockpicking.return_speed * seconds, 0);
    if (turned == 0)
    {
        double before = angle;
        int    keys   = (Input::IsDown("base:menu_right") ? 1 : 0) - (Input::IsDown("base:menu_left") ? 1 : 0);
        angle = Math::Clamped(angle + Input::look_x * player.lockpicking.pick_per_pixel + keys * player.lockpicking.pick_speed * seconds, -full_turn, full_turn);
        if (Math::Floor(before / pin_spacing) != Math::Floor(angle / pin_spacing))
        {
            Sound::Play("sound:lock_pin", target);
        }
    }
}

void Ray(float x, float y, float degrees, float from, float to, float thickness, uint colour)
{
    Ui::Line(x + Math::Sin(degrees) * from, y - Math::Cos(degrees) * from, x + Math::Sin(degrees) * to, y - Math::Cos(degrees) * to, thickness, colour);
}

void Disc(float x, float y, float radius, uint colour)
{
    Ui::Rounded(x - radius, y - radius, radius * 2, radius * 2, radius, 1, colour);
}

void DrawLock(Part::Lock lock)
{
    float  x       = Ui::width * 0.5;
    float  y       = Ui::height * 0.46;
    float  radius  = Ui::height * 0.2;
    float  shaking = strains ? 1.6 * Math::Sin(wear * 9170) : 0;
    string help    = "MOUSE OR " + KeysOf("base:menu_left", "base:menu_right") + " MOVE THE PICK   " + KeysOf("base:menu_select") + " HOLD TO TURN   " + KeysOf("base:menu_back") + " LEAVE";
    Veil(0.7);
    Disc(x, y, radius * 1.25, dark_edge);
    Disc(x, y, radius * 1.23, brass);
    Disc(x, y, radius, rim);
    Disc(x, y, radius * 0.97, plug);
    Ray(x, y, turned,          radius * -0.30, radius * 0.30, radius * 0.08,  keyway);
    Ray(x, y, turned + 180,    radius * 0.18,  radius * 1.6,  radius * 0.045,  tension);
    Ray(x, y, angle + shaking, radius * 0.25,  radius * 1.6,  radius * 0.04,  Mixed(clean, 0xff4d4dff, float(Math::Clamped(wear, 0, 1))));
    Ui::font = "cyberfall:font_label";
    GlowingCentered(x, Ui::height * 0.05, (target.name + "   -   LOCK: " + TitleOf(lock.level)).upper, pink_pale);
    Ui::font = "cyberfall:font_mid";
    GlowingCentered(x, Ui::height * 0.1, (player.lockpicking.skill.name + " " + SkillNow() + "   -   LOCKPICKS " + PicksLeft()).upper, cactus);
    Ui::font = "cyberfall:font_page";
    Ui::Text(x - Ui::TextWidth(help) * 0.5, Ui::height * 0.93, help, pink_text_dim);
}

void OnUpdate(float seconds)
{
    if (!picking || Input::is_paused)
    {
        return;
    }
    if (player.is_down || !target.lock.exists || !target.lock.locked || !player.lockpicking.exists)
    {
        StopPicking();
        return;
    }
    bool holding = armed && Input::IsDown("base:menu_select");
    if (holding)
    {
        Turn(target.lock, seconds);
    }
    else
    {
        Release(seconds);
        if (pressed)
        {
            player.lockpicking.wear = wear;
        }
    }
    pressed = holding;
    if (picking)
    {
        DrawLock(target.lock);
    }
}
