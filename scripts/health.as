#include "salvage.as"

const float bar_seconds   = 4;
const float edge_seconds  = 0.6;
const float wedge_seconds = 1;
const float faint_share   = 0.25;

const Content::CombatRules rules = "base:combat";

float   bar_left   = 0;
float   edge_left  = 0;
float   wedge_left = 0;
Vector3 blow_from;

Vector3 SeenFromPlayer(Vector3 way)
{
    return way.level.length < 0.001 ? Vector3(0, 0, 1) : Math::Heading(player.yaw - way.yaw);
}

void OnHurt(Part::Health health, Object attacker)
{
    if (health.object == player)
    {
        blow_from  = attacker.exists ? attacker.position : player.position;
        wedge_left = attacker.exists ? wedge_seconds : 0;
        edge_left  = edge_seconds;
        bar_left   = bar_seconds;
    }
}

void OnSceneOpened()
{
    bar_left   = 0;
    edge_left  = 0;
    wedge_left = 0;
}

void DrawEdges(float strength)
{
    for (int ring = 0; ring < 6; ring++)
    {
        float inset  = ring * 14;
        uint  colour = Ui::Faded(0xa01c1470, strength * (1 - ring / 6.0));
        Ui::Rectangle(inset,                  inset,                   Ui::width - 2 * inset, 14,                          colour);
        Ui::Rectangle(inset,                  Ui::height - inset - 14, Ui::width - 2 * inset, 14,                          colour);
        Ui::Rectangle(inset,                  inset + 14,              14,                    Ui::height - 2 * inset - 28, colour);
        Ui::Rectangle(Ui::width - inset - 14, inset + 14,              14,                    Ui::height - 2 * inset - 28, colour);
    }
}

void DrawWedge()
{
    Vector3 way  = SeenFromPlayer(blow_from - player.position);
    uint    tint = Ui::Faded(0xd8402ce0, wedge_left / wedge_seconds);
    float   x    = Ui::width * 0.5 + way.x * 90;
    float   y    = Ui::height * 0.5 - way.z * 90;
    Ui::Line(x, y, x - way.z * 26 - way.x * 8, y - way.x * 26 + way.z * 8, 6, tint);
    Ui::Line(x, y, x + way.z * 26 - way.x * 8, y + way.x * 26 + way.z * 8, 6, tint);
}

double ShareLeft()
{
    return 1 - player.health.lost / (player.health.most + player.health.bonus);
}

void DrawHealth()
{
    float share = Math::Clamped(ShareLeft(), 0, 1);
    float width = Ui::width * 0.16;
    float tall  = Ui::height * 0.012;
    float x     = Ui::width * 0.02;
    float y     = Ui::height * 0.95;
    Ui::font = "cyberfall:font_page";
    Ui::Rectangle(x - 2, y - 2, width + 4, tall + 4, 0x0000008c);
    Ui::Rectangle(x, y, width * share, tall, Mixed(0xe61a33ff, 0x40f2ffff, share));
    Ui::Shadowed(x, y - Ui::line_height - 4, ("LV " + Player::level + "   HP " + Math::Round((player.health.most + player.health.bonus) * share) + "/" + Math::Round(player.health.most + player.health.bonus)), 0xccf2ffd9);
}

void DrawDeath()
{
    Ui::Rectangle(0, 0, Ui::width, Ui::height, Ui::Faded(0x000000e0, Player::down_seconds / rules.dark_seconds));
    if (Player::down_seconds >= rules.dark_seconds)
    {
        Ui::font = "cyberfall:font_title";
        GlowingCentered(Ui::width * 0.5, Ui::height * 0.36, "YOU DIED", 0xe61a33f2);
        Ui::font = "cyberfall:font_mid";
        Ui::Centered(Ui::width * 0.5, Ui::height * 0.55, Ui::Key("base:interact") + (Game::has_save ? " LOAD THE LAST SAVE" : " START THIS PLACE AGAIN"), pink_pale);
    }
}

void OnUpdate(float seconds)
{
    if (Input::is_paused || !player.health.exists)
    {
        return;
    }
    if (player.is_down)
    {
        DrawDeath();
        return;
    }
    bar_left    = ShareLeft() < 1 ? bar_seconds : bar_left - seconds;
    edge_left  -= seconds;
    wedge_left -= seconds;
    float edges = Math::Maximum(edge_left > 0 ? edge_left / edge_seconds * (1.3 - ShareLeft()) : 0, ShareLeft() < faint_share ? 0.35 : 0);
    if (edges > 0)
    {
        DrawEdges(edges);
    }
    if (wedge_left > 0)
    {
        DrawWedge();
    }
    if (bar_left > 0 || (player.hands.exists && player.hands.drawn))
    {
        DrawHealth();
    }
}
