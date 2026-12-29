#include "salvage.as"

const uint grey  = 0x9aa2abff;
const uint track = 0x0000008c;

float  mark_left   = 0;
float  mark_size   = 0;
float  victim_left = 0;
uint   mark_colour = 0;
Object victim;

void OnHurt(Part::Health health, Object attacker, Combat::Hit hit)
{
    if (attacker != player || health.object == player)
    {
        return;
    }
    victim      = health;
    victim_left = 3;
    mark_left   = hit.deadly ? 0.25 : 0.12;
    mark_size   = hit.factor >= 1.5 ? 1.5 : 1;
    mark_colour = hit.deadly ? pink : hit.armour * 2 > hit.damage ? grey : Ui::white;
}

void OnSceneOpened()
{
    mark_left   = 0;
    victim_left = 0;
    victim      = Object();
}

void DrawCrosshair(Content::Handling handling)
{
    float eased = Player::aimed * Player::aimed * (3 - 2 * Player::aimed);
    float view  = Player::view_angle / (1 + (handling.aim_zoom - 1) * eased);
    float gap   = handling.kind == "shot" ? Math::Maximum(Math::Tan(Player::spread) / Math::Tan(view * 0.5) * Ui::height * 0.5, 3) : 3;
    float x     = Ui::width * 0.5;
    float y     = Ui::height * 0.5;
    float share = (1 - eased) * Player::raised;
    if (share < 0.04)
    {
        return;
    }
    for (int pass = 1; pass >= 0; pass--)
    {
        uint colour = Ui::Faded(pass == 1 ? 0x00000068 : 0xffffffd0, share);
        Ui::Rectangle(x - gap - 7 + pass, y - 1 + pass,       7, 2, colour);
        Ui::Rectangle(x + gap + pass,     y - 1 + pass,       7, 2, colour);
        Ui::Rectangle(x - 1 + pass,       y - gap - 7 + pass, 2, 7, colour);
        Ui::Rectangle(x - 1 + pass,       y + gap + pass,     2, 7, colour);
    }
}

void DrawMarks()
{
    float x = Ui::width * 0.5;
    float y = Ui::height * 0.5;
    if (mark_left > 0)
    {
        for (int side = -1; side <= 1; side += 2)
        {
            Ui::Line(x + side * 5 * mark_size, y - 5 * mark_size, x + side * 11 * mark_size, y - 11 * mark_size, 2, mark_colour);
            Ui::Line(x + side * 5 * mark_size, y + 5 * mark_size, x + side * 11 * mark_size, y + 11 * mark_size, 2, mark_colour);
        }
    }
    if (victim_left > 0 && victim.health.exists)
    {
        Ui::Centered(x, y + 62, victim.name.upper, pink_pale);
        Ui::Rectangle(x - 70, y + 66 + Ui::line_height, 140, 3, track);
        Ui::Rectangle(x - 70, y + 66 + Ui::line_height, 140 * Math::Maximum(1 - victim.health.lost / (victim.health.most + victim.health.bonus), 0), 3, pink);
    }
}

void DrawAmmunition(Content::Handling handling)
{
    Part::Weapon weapon = player.held.weapon;
    if (!weapon.exists)
    {
        return;
    }
    if (handling.magazine > 0 && weapon.ammunition.exists)
    {
        string rounds = (handling.magazine - weapon.spent) + " / " + player.items.Count(weapon.ammunition);
        Ui::font = "cyberfall:font_big";
        Glowing(Ui::width * 0.98 - Ui::TextWidth(rounds), Ui::height * 0.965 - Ui::line_height, rounds, weapon.spent >= handling.magazine ? pink : cactus);
    }
    string worn = weapon.wear < 0.005 ? player.held.name.upper : player.held.name.upper + "  " + Math::Floor((1 - weapon.wear) * 100 + 0.5) + "%";
    Ui::font = "cyberfall:font_page";
    Ui::Shadowed(Ui::width * 0.98 - Ui::TextWidth(worn), Ui::height * 0.965 - Ui::height * 0.034 - Ui::line_height * 1.5, worn, weapon.wear > Content::RepairRules("base:repairs").worn_from ? pink : pink_pale);
}

void OnUpdate(float seconds)
{
    if (Input::is_paused || Input::menu_open || Dialogue::is_active || player.is_down || Player::is_free_camera)
    {
        return;
    }
    mark_left   -= seconds;
    victim_left -= seconds;
    DrawMarks();
    if (player.hands.drawn && player.handling.exists && !Player::vehicle.exists)
    {
        DrawCrosshair(player.handling);
        DrawAmmunition(player.handling);
    }
}
