#include "salvage.as"

const uint grey  = 0x9aa2abff;
const uint track = 0x0000008c;

float  mark_left   = 0;
float  mark_size   = 0;
float  victim_left = 0;
uint   mark_colour = 0;
object victim;

void on_hurt(part::health health, object attacker, combat::hit hit)
{
    if (attacker != player || health.object == player)
    {
        return;
    }
    victim      = health;
    victim_left = 3;
    mark_left   = hit.deadly ? 0.25 : 0.12;
    mark_size   = hit.factor >= 1.5 ? 1.5 : 1;
    mark_colour = hit.deadly ? pink : hit.armour * 2 > hit.damage ? grey : ui::white;
}

void on_scene_opened()
{
    mark_left   = 0;
    victim_left = 0;
    victim      = object();
}

void draw_crosshair(content::handling handling)
{
    float eased = player::aimed * player::aimed * (3 - 2 * player::aimed);
    float view  = player::view_angle / (1 + (handling.aim_zoom - 1) * eased);
    float gap   = handling.kind == "shot" ? math::maximum(math::tan(player::spread) / math::tan(view * 0.5) * ui::height * 0.5, 3) : 3;
    float x     = ui::width * 0.5;
    float y     = ui::height * 0.5;
    float share = (1 - eased) * player::raised;
    if (share < 0.04)
    {
        return;
    }
    for (int pass = 1; pass >= 0; pass--)
    {
        uint colour = ui::faded(pass == 1 ? 0x00000068 : 0xffffffd0, share);
        ui::rectangle(x - gap - 7 + pass, y - 1 + pass,       7, 2, colour);
        ui::rectangle(x + gap + pass,     y - 1 + pass,       7, 2, colour);
        ui::rectangle(x - 1 + pass,       y - gap - 7 + pass, 2, 7, colour);
        ui::rectangle(x - 1 + pass,       y + gap + pass,     2, 7, colour);
    }
}

void draw_marks()
{
    float x = ui::width * 0.5;
    float y = ui::height * 0.5;
    if (mark_left > 0)
    {
        for (int side = -1; side <= 1; side += 2)
        {
            ui::line(x + side * 5 * mark_size, y - 5 * mark_size, x + side * 11 * mark_size, y - 11 * mark_size, 2, mark_colour);
            ui::line(x + side * 5 * mark_size, y + 5 * mark_size, x + side * 11 * mark_size, y + 11 * mark_size, 2, mark_colour);
        }
    }
    if (victim_left > 0 && victim.health.exists)
    {
        ui::centered(x, y + 62, victim.name.upper, pink_pale);
        ui::rectangle(x - 70, y + 66 + ui::line_height, 140, 3, track);
        ui::rectangle(x - 70, y + 66 + ui::line_height, 140 * math::maximum(1 - victim.health.lost / (victim.health.most + victim.health.bonus), 0), 3, pink);
    }
}

void draw_ammunition(content::handling handling)
{
    part::weapon weapon = player.held.weapon;
    if (!weapon.exists)
    {
        return;
    }
    if (handling.magazine > 0 && weapon.ammunition.exists)
    {
        string rounds = (handling.magazine - weapon.spent) + " / " + player.items.count(weapon.ammunition);
        ui::font = "cyberfall:font_big";
        glowing(ui::width * 0.98 - ui::text_width(rounds), ui::height * 0.965 - ui::line_height, rounds, weapon.spent >= handling.magazine ? pink : cactus);
    }
    string worn = weapon.wear < 0.005 ? player.held.name.upper : player.held.name.upper + "  " + math::floor((1 - weapon.wear) * 100 + 0.5) + "%";
    ui::font = "cyberfall:font_page";
    ui::shadowed(ui::width * 0.98 - ui::text_width(worn), ui::height * 0.965 - ui::height * 0.034 - ui::line_height * 1.5, worn, weapon.wear > content::repair_rules("base:repairs").worn_from ? pink : pink_pale);
}

void on_update(float seconds)
{
    if (input::is_paused || input::menu_open || dialogue::is_active || player.is_down || player::is_free_camera)
    {
        return;
    }
    mark_left   -= seconds;
    victim_left -= seconds;
    draw_marks();
    if (player.hands.drawn && player.handling.exists && !player::vehicle.exists)
    {
        draw_crosshair(player.handling);
        draw_ammunition(player.handling);
    }
}
