#include "../shared/oasis.as"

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

void DrawPart(string name, float x, float y, float size, double turn, uint colour = 0xffffffff)
{
    Ui::Picture(name, x - size * 0.5, y - size * 0.5, size, size, colour, turn);
}

void DrawLock(Part::Lock lock)
{
    float  u       = Unit();
    float  width   = Math::Minimum(Ui::width * 0.8, Ui::height * 1.02);
    float  height  = Ui::height * 0.74;
    float  x       = (Ui::width - width) * 0.5;
    float  y       = Ui::height * 0.12;
    float  size    = Ui::height * 0.52;
    float  middle  = x + u * 12 + size * 0.5;
    float  centre  = y + u * 36 + size * 0.5;
    float  side    = x + size + u * 24;
    float  wide    = width - size - u * 36;
    float  shaking = strains ? 1.6 * Math::Sin(wear * 9170) : 0;
    string help    = "MOUSE OR " + KeysOf("base:menu_left", "base:menu_right") + " MOVE THE PICK   " + KeysOf("base:menu_select") + " HOLD TO TURN   " + KeysOf("base:menu_back") + " LEAVE";
    Popup(x, y, width, height);
    Box(x + u * 7, y + u * 7, width - u * 14, u * 22);
    Icon("lock", x + u * 13, y + u * 12, u * 12, amber);
    Ui::font = "cyberfall:heading";
    Ui::Text(x + u * 31, y + u * 18 - Ui::line_height * 0.5, Fitted(target.name.upper, width * 0.6), rose);
    TextRight(x + width - u * 14, y + u * 18 - Ui::line_height * 0.5, TitleOf(lock.level).upper, amber);
    DrawPart("lock_housing",       middle, centre, size,               0);
    DrawPart("lock_rotor",         middle, centre, size * 264.0 / 420, turned);
    DrawPart("lock_torque_handle", middle, centre, size,               turned);
    DrawPart("lock_probe",         middle, centre, size,               angle + shaking, Mixed(0xffffffff, 0xff5a4aff, float(Math::Clamped(wear, 0, 1))));
    float row = Head(side, centre - size * 0.44, wide, "Cylinder");
    Bar(side, row + u, wide, u * 8, turned / full_turn, amber);
    row = Head(side, row + u * 20, wide, "This pick");
    Bar(side, row + u, wide, u * 8, 1 - wear, wear > 0.6 ? danger : lime);
    row = Head(side, row + u * 20, wide, "Status");
    Ui::font = "cyberfall:segment_words";
    Ui::Text(side, row, strains ? "STUCK" : turned > 0 ? "TURNING" : "STEADY", strains ? danger : lime);
    row = Pair(side, row + u * 24, wide, player.lockpicking.skill.name, "" + SkillNow());
    Pair(side, row, wide, "Lockpicks", "" + PicksLeft());
    Box(x + u * 7, y + height - u * 27, width - u * 14, u * 20);
    Ui::font = "cyberfall:font_small";
    Ui::Text(x + (width - Ui::TextWidth(help)) * 0.5, y + height - u * 17 - Ui::line_height * 0.5, help, rose);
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
