#include "../shared/oasis.as"

const float edge_seconds  = 0.6;
const float wedge_seconds = 1;
const float faint_share   = 0.25;

const Content::CombatRules rules = "base:combat";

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
    }
}

void OnSceneOpened()
{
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
    float  u      = Unit();
    float  share  = Math::Clamped(ShareLeft(), 0, 1);
    uint   tint   = share < faint_share ? danger : lime;
    float  x      = Ui::width * 0.022;
    float  width  = Math::Minimum(Ui::width * 0.21, Ui::height * 0.4);
    float  height = Ui::height * 0.055;
    float  y      = Ui::height * 0.965 - height;
    Chip(x, y, width, height);
    Icon("health", x + u * 5, y + height * 0.5 - u * 5, u * 10, share < faint_share ? danger : amber);
    Ui::font = "cyberfall:font_page";
    Ui::Text(x + u * 18, y + (height - Ui::line_height) * 0.5, "HP", cream);
    Ui::font = "cyberfall:number_small";
    float  digits = Ui::TextWidth("888");
    Digits(x + width - u * 8, y + (height - Ui::line_height) * 0.5, Padded(int64(Math::Round((player.health.most + player.health.bonus) * share)), 3), tint, true);
    Bar(x + u * 31, y + height * 0.5 - u * 3, width - u * 45 - digits, u * 6, share, tint);
}

void DrawDeath()
{
    Ui::Rectangle(0, 0, Ui::width, Ui::height, Ui::Faded(0x000000e0, Player::down_seconds / rules.dark_seconds));
    if (Player::down_seconds >= rules.dark_seconds)
    {
        Ui::font = "cyberfall:death_words";
        Ui::Centered(Ui::width * 0.5, Ui::height * 0.33, "YOU DIED", danger);
        Ui::font = "cyberfall:font_mid";
        Ui::Centered(Ui::width * 0.5, Ui::height * 0.55, Ui::Key("base:interact") + (Game::has_save ? " LOAD THE LAST SAVE" : " START THIS PLACE AGAIN"), cream);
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
    if (!IsBusy())
    {
        DrawHealth();
    }
}
