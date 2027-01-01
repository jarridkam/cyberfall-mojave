#include "../shared/oasis.as"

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
    mark_colour = hit.deadly ? danger : hit.armour * 2 > hit.damage ? grey : Ui::white;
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
        string name = Fitted(victim.name.upper, ThirdWide() - 24);
        Ui::Claim(x - Math::Maximum(Ui::TextWidth(name) * 0.5, 70), y + 62, Math::Maximum(Ui::TextWidth(name), 140), Ui::line_height + 7);
        Ui::Centered(x, y + 62, name, cream);
        Ui::Rectangle(x - 70, y + 66 + Ui::line_height, 140, 3, track);
        Ui::Rectangle(x - 70, y + 66 + Ui::line_height, 140 * Math::Maximum(1 - victim.health.lost / (victim.health.most + victim.health.bonus), 0), 3, danger);
    }
}

void DrawAmmunition(Content::Handling handling)
{
    Part::Weapon weapon = player.held.weapon;
    if (!weapon.exists)
    {
        return;
    }
    float u      = Unit();
    float width  = Math::Minimum(Ui::width * 0.15, Ui::height * 0.27);
    float height = Ui::height * 0.073;
    float x      = Ui::width * 0.978 - width;
    float y      = Ui::height * 0.965 - height;
    bool  shoots = handling.magazine > 0 && weapon.ammunition.exists;
    float drawn  = shoots && !IsLong(player.held.prototype) ? height * 1.06 : width * 0.46;
    Bracket(x, y, width, height);
    Ui::Picture("outline_" + player.held.prototype.mesh, x + u * 5 + (width * 0.46 - drawn) * 0.5, y + (height - drawn) * 0.5, drawn, drawn, amber);
    if (shoots)
    {
        uint tint = weapon.spent >= handling.magazine ? danger : amber;
        Ui::font = "cyberfall:ammo_number";
        float digits = Ui::line_height;
        Digits(x + width - u * 7, y + u * 4 + digits * 0.5, Padded(Math::Minimum(player.items.Count(weapon.ammunition), 999), 3), amber, true);
        float edge = x + width - u * 14 - Ui::TextWidth("888");
        Ui::font = "cyberfall:ammo_number";
        TextRight(edge, y + u * 4, Padded(handling.magazine - weapon.spent, handling.magazine > 99 ? 3 : 2), tint);
    }
    Ui::font = "cyberfall:font_small";
    TextRight(x + width - u * 7, y + height - Ui::line_height - u * 4, Fitted(player.held.name, width * 0.48), cream);
    TextRight(x + width - u * 7, y + height - Ui::line_height * 2 - u * 5, weapon.wear < 0.005 || shoots ? "" : Math::Floor((1 - weapon.wear) * 100 + 0.5) + "%", amber);
}

void OnUpdate(float seconds)
{
    if (IsBusy() || Player::is_free_camera)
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
