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
object         target;
sound::playing straining;

string title_of(int64 level)
{
    content::lock_grade found;
    foreach (auto grade : content::every_lock_grade)
    {
        bool fits = grade.below > level;
        found = !found.exists || (found.below > level ? fits && grade.below < found.below : grade.below > found.below) ? grade : found;
    }
    return found.name;
}

int64 skill_now()
{
    return skill::value(player.lockpicking.skill);
}

int64 picks_left()
{
    return player.items.count(player.lockpicking.tool);
}

void begin_picking(object thing)
{
    picking              = true;
    armed                = false;
    pressed              = false;
    strains              = false;
    target               = thing;
    angle                = 0;
    turned               = 0;
    wear                 = player.lockpicking.wear;
    input::menu_open     = true;
    input::hides_pointer = true;
}

void stop_picking()
{
    picking          = false;
    input::menu_open = false;
    if (player.lockpicking.exists)
    {
        player.lockpicking.wear = wear;
    }
}

bool on_pick(part::lock lock, object actor)
{
    if (actor != player || input::menu_open)
    {
        return false;
    }
    begin_picking(lock);
    return true;
}

void on_pick_broken()
{
    ui::notify(picks_left() == 0 ? "Your last lockpick broke" : "Your lockpick broke");
}

void on_scene_opened()
{
    if (picking)
    {
        stop_picking();
    }
}

void on_action_pressed(content::action action)
{
    if (picking && action == "base:menu_back")
    {
        stop_picking();
    }
    else if (picking && action == "base:menu_select")
    {
        armed = true;
    }
}

double sweet_width(int64 level)
{
    return player.lockpicking.sweet_width * math::power(2, -level / player.lockpicking.sweet_halving);
}

double partial_width(int64 level)
{
    return math::clamped((player.lockpicking.partial_width - player.lockpicking.partial_loss * level) * (0.775 + 0.015 * skill_now()), 0.1, 180);
}

double sweet_spot(int64 level)
{
    return (target.random("lock spot") * 2 - 1) * (full_turn - sweet_width(level) * 0.5);
}

double turning_limit(int64 level)
{
    double outside = math::maximum(math::absolute(angle - sweet_spot(level)) - sweet_width(level) * 0.5, 0);
    return full_turn * math::clamped(1 - outside / partial_width(level), 0, 1);
}

void break_pick()
{
    armed  = false;
    angle  = 0;
    turned = 0;
    wear   = 0;
    event::send("base:pick_broken", target, player);
    if (player.items.remove(player.lockpicking.tool) == 0 || picks_left() == 0)
    {
        stop_picking();
    }
}

void turn(part::lock lock, float seconds)
{
    double limit = turning_limit(lock.level);
    turned  = math::clamped(turned + player.lockpicking.turn_speed * seconds, 0, limit);
    strains = false;
    if (turned >= full_turn)
    {
        stop_picking();
        event::send("base:picked", target, player);
    }
    else if (turned >= limit)
    {
        strains = true;
        wear   += seconds / math::maximum(player.lockpicking.strain_seconds + player.lockpicking.strain_per_skill * skill_now(), 0.01) / math::maximum(1 + player::bonus("bonus:steady_picks"), 0.1);
        if (!straining.exists)
        {
            straining = sound::play("sound:lock_strain", target);
        }
        if (wear >= 1)
        {
            break_pick();
        }
    }
}

void release(float seconds)
{
    strains = false;
    turned  = math::maximum(turned - player.lockpicking.return_speed * seconds, 0);
    if (turned == 0)
    {
        double before = angle;
        int    keys   = (input::is_down("base:menu_right") ? 1 : 0) - (input::is_down("base:menu_left") ? 1 : 0);
        angle = math::clamped(angle + input::look_x * player.lockpicking.pick_per_pixel + keys * player.lockpicking.pick_speed * seconds, -full_turn, full_turn);
        if (math::floor(before / pin_spacing) != math::floor(angle / pin_spacing))
        {
            sound::play("sound:lock_pin", target);
        }
    }
}

void ray(float x, float y, float degrees, float from, float to, float thickness, uint colour)
{
    ui::line(x + math::sin(degrees) * from, y - math::cos(degrees) * from, x + math::sin(degrees) * to, y - math::cos(degrees) * to, thickness, colour);
}

void disc(float x, float y, float radius, uint colour)
{
    ui::rounded(x - radius, y - radius, radius * 2, radius * 2, radius, 1, colour);
}

void draw_lock(part::lock lock)
{
    float  x       = ui::width * 0.5;
    float  y       = ui::height * 0.46;
    float  radius  = ui::height * 0.2;
    float  shaking = strains ? 1.6 * math::sin(wear * 9170) : 0;
    string help    = "MOUSE OR " + keys_of("base:menu_left", "base:menu_right") + " MOVE THE PICK   " + keys_of("base:menu_select") + " HOLD TO TURN   " + keys_of("base:menu_back") + " LEAVE";
    veil(0.7);
    disc(x, y, radius * 1.25, dark_edge);
    disc(x, y, radius * 1.23, brass);
    disc(x, y, radius, rim);
    disc(x, y, radius * 0.97, plug);
    ray(x, y, turned,          radius * -0.30, radius * 0.30, radius * 0.08,  keyway);
    ray(x, y, turned + 180,    radius * 0.18,  radius * 1.6,  radius * 0.045,  tension);
    ray(x, y, angle + shaking, radius * 0.25,  radius * 1.6,  radius * 0.04,  mixed(clean, 0xff4d4dff, float(math::clamped(wear, 0, 1))));
    ui::font = "cyberfall:font_label";
    glowing_centered(x, ui::height * 0.05, (target.name + "   -   LOCK: " + title_of(lock.level)).upper, pink_pale);
    ui::font = "cyberfall:font_mid";
    glowing_centered(x, ui::height * 0.1, (player.lockpicking.skill.name + " " + skill_now() + "   -   LOCKPICKS " + picks_left()).upper, cactus);
    ui::font = "cyberfall:font_page";
    ui::text(x - ui::text_width(help) * 0.5, ui::height * 0.93, help, pink_text_dim);
}

void on_update(float seconds)
{
    if (!picking || input::is_paused)
    {
        return;
    }
    if (player.is_down || !target.lock.exists || !target.lock.locked || !player.lockpicking.exists)
    {
        stop_picking();
        return;
    }
    bool holding = armed && input::is_down("base:menu_select");
    if (holding)
    {
        turn(target.lock, seconds);
    }
    else
    {
        release(seconds);
        if (pressed)
        {
            player.lockpicking.wear = wear;
        }
    }
    pressed = holding;
    if (picking)
    {
        draw_lock(target.lock);
    }
}
