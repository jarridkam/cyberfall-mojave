#include "../shared/oasis.as"

const float edge_seconds  = 0.6;
const float wedge_seconds = 1;
const float faint_share   = 0.25;
const float worn_share    = 0.6;
const int   ticks         = 24;
const uint  healthy       = 0x7fd04fff;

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

uint ColourOfHealth(float share)
{
    return share < faint_share ? danger : share < worn_share ? amber : healthy;
}

void Ticks(float x, float y, float width, float height, float share, uint colour)
{
    float step = width / ticks;
    float lit  = share * ticks;
    for (int index = 0; index < ticks; index++)
    {
        float left = Math::Floor(x + index * step);
        float wide = Math::Maximum(2, Math::Floor(step * 0.62));
        Ui::Rectangle(left, y, wide, height, Ui::Faded(amber, 0.07));
        if (lit > index)
        {
            Ui::Rectangle(left, y, wide, height, Ui::Faded(colour, Math::Clamped(lit - index, 0.25, 1)));
        }
    }
}

void Gauge(float x, float y, float width, float words, string name, float share, uint colour)
{
    Ui::Text(x, y, name, amber);
    Ticks(x + words, y + Ui::line_height * 0.28, width - words, Ui::line_height * 0.44, share, colour);
}

void DrawGauges()
{
    float u      = Unit();
    bool  tires  = Player::most_stamina > 0;
    float share  = Math::Clamped(ShareLeft(), 0, 1);
    Ui::font = "cyberfall:gauge_words";
    float words  = Ui::TextWidth("HP") + u * 5;
    float width  = Math::Minimum(Ui::width * 0.15, Ui::height * 0.27);
    float row    = Ui::line_height * 1.05;
    float height = u * 5 + row * (tires ? 2 : 1);
    float x      = Ui::width * 0.022;
    float y      = Ui::height * 0.965 - height;
    Bracket(x, y, width, height);
    Gauge(x + u * 5, y + u * 2.5, width - u * 10, words, "HP", share, ColourOfHealth(share));
    if (tires)
    {
        Gauge(x + u * 5, y + u * 2.5 + row, width - u * 10, words, "ST", float(Player::stamina / Player::most_stamina), Player::is_winded ? Ui::Faded(amber, 0.45) : amber);
    }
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
        DrawGauges();
    }
}
