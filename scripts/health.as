#include "salvage.as"

const float bar_seconds   = 4;
const float edge_seconds  = 0.6;
const float wedge_seconds = 1;
const float faint_share   = 0.25;

const content::combat_rules rules = "base:combat";

float   bar_left   = 0;
float   edge_left  = 0;
float   wedge_left = 0;
vector3 blow_from;

vector3 seen_from_player(vector3 way)
{
    return way.level.length < 0.001 ? vector3(0, 0, 1) : math::heading(player.yaw - way.yaw);
}

void on_hurt(part::health health, object attacker)
{
    if (health.object == player)
    {
        blow_from  = attacker.exists ? attacker.position : player.position;
        wedge_left = attacker.exists ? wedge_seconds : 0;
        edge_left  = edge_seconds;
        bar_left   = bar_seconds;
    }
}

void on_scene_opened()
{
    bar_left   = 0;
    edge_left  = 0;
    wedge_left = 0;
}

void draw_edges(float strength)
{
    for (int ring = 0; ring < 6; ring++)
    {
        float inset  = ring * 14;
        uint  colour = ui::faded(0xa01c1470, strength * (1 - ring / 6.0));
        ui::rectangle(inset,                  inset,                   ui::width - 2 * inset, 14,                          colour);
        ui::rectangle(inset,                  ui::height - inset - 14, ui::width - 2 * inset, 14,                          colour);
        ui::rectangle(inset,                  inset + 14,              14,                    ui::height - 2 * inset - 28, colour);
        ui::rectangle(ui::width - inset - 14, inset + 14,              14,                    ui::height - 2 * inset - 28, colour);
    }
}

void draw_wedge()
{
    vector3 way  = seen_from_player(blow_from - player.position);
    uint    tint = ui::faded(0xd8402ce0, wedge_left / wedge_seconds);
    float   x    = ui::width * 0.5 + way.x * 90;
    float   y    = ui::height * 0.5 - way.z * 90;
    ui::line(x, y, x - way.z * 26 - way.x * 8, y - way.x * 26 + way.z * 8, 6, tint);
    ui::line(x, y, x + way.z * 26 - way.x * 8, y + way.x * 26 + way.z * 8, 6, tint);
}

double share_left()
{
    return 1 - player.health.lost / (player.health.most + player.health.bonus);
}

void draw_health()
{
    float share = math::clamped(share_left(), 0, 1);
    float width = ui::width * 0.16;
    float tall  = ui::height * 0.012;
    float x     = ui::width * 0.02;
    float y     = ui::height * 0.95;
    ui::font = "cyberfall:font_page";
    ui::rectangle(x - 2, y - 2, width + 4, tall + 4, 0x0000008c);
    ui::rectangle(x, y, width * share, tall, mixed(0xe61a33ff, 0x40f2ffff, share));
    ui::shadowed(x, y - ui::line_height - 4, ("LV " + player::level + "   HP " + math::round((player.health.most + player.health.bonus) * share) + "/" + math::round(player.health.most + player.health.bonus)), 0xccf2ffd9);
}

void draw_death()
{
    ui::rectangle(0, 0, ui::width, ui::height, ui::faded(0x000000e0, player::down_seconds / rules.dark_seconds));
    if (player::down_seconds >= rules.dark_seconds)
    {
        ui::font = "cyberfall:font_title";
        glowing_centered(ui::width * 0.5, ui::height * 0.36, "YOU DIED", 0xe61a33f2);
        ui::font = "cyberfall:font_mid";
        ui::centered(ui::width * 0.5, ui::height * 0.55, ui::key("base:interact") + (game::has_save ? " LOAD THE LAST SAVE" : " START THIS PLACE AGAIN"), pink_pale);
    }
}

void on_update(float seconds)
{
    if (input::is_paused || !player.health.exists)
    {
        return;
    }
    if (player.is_down)
    {
        draw_death();
        return;
    }
    bar_left    = share_left() < 1 ? bar_seconds : bar_left - seconds;
    edge_left  -= seconds;
    wedge_left -= seconds;
    float edges = math::maximum(edge_left > 0 ? edge_left / edge_seconds * (1.3 - share_left()) : 0, share_left() < faint_share ? 0.35 : 0);
    if (edges > 0)
    {
        draw_edges(edges);
    }
    if (wedge_left > 0)
    {
        draw_wedge();
    }
    if (bar_left > 0 || (player.hands.exists && player.hands.drawn))
    {
        draw_health();
    }
}
