#include "salvage.as"

const float half_view     = 80;
const float fading        = 18;
const float aim           = 5;
const float nearly_far    = 400;
const float covering      = 28;
const float storey        = 3.5;
const float worth_known   = 200;
const float worth_unknown = 70;
const uint  ground        = 0x0000008c;

const uint sand  = 0xffd999ff;
const uint north = 0xff594dff;

bool IsFollowed(Map::Mark mark)
{
    return mark.is_quest || mark.is_waypoint;
}

bool IsShown(Map::Mark mark)
{
    return !mark.is_inside && (IsFollowed(mark) || mark.distance < (mark.is_discovered ? worth_known : worth_unknown));
}

float StripTall()
{
    return Ui::height * 0.036;
}

float StripWidth()
{
    return Math::Clamped(Ui::height * 0.68, 300, Ui::width * 0.6);
}

float ShareOf(float turn)
{
    return Math::Clamped((half_view - Math::Absolute(turn)) / fading, 0, 1);
}

float PlaceOf(float turn)
{
    return Ui::width * 0.5 + Math::Clamped(turn, -half_view, half_view) / half_view * StripWidth() * 0.5;
}

string LetterOf(int angle)
{
    return angle == 0 ? "N" : angle == 45 ? "NE" : angle == 90 ? "E" : angle == 135 ? "SE" : angle == 180 ? "S" : angle == 225 ? "SW" : angle == 270 ? "W" : angle == 315 ? "NW" : "";
}

bool IsCovered(float place)
{
    foreach (Map::Mark mark : Map::around)
    {
        if (IsShown(mark) && Math::Absolute(PlaceOf(Math::TurnBetween(Map::heading, mark.bearing)) - place) < covering)
        {
            return true;
        }
    }
    return false;
}

void DrawDirections(float top)
{
    for (int angle = 0; angle < 360; angle += 15)
    {
        float  turn   = Math::TurnBetween(Map::heading, angle);
        string letter = LetterOf(angle);
        if (ShareOf(turn) == 0)
        {
            continue;
        }
        if (letter == "")
        {
            Ui::Rectangle(PlaceOf(turn), top + StripTall() * 0.5 - 4, 1, 8, Ui::Faded(sand, ShareOf(turn) * 0.45));
        }
        else
        {
            Ui::Text(PlaceOf(turn) - Ui::TextWidth(letter) * 0.5, top + (StripTall() - Ui::line_height) * 0.5, letter, Ui::Faded(angle == 0 ? north : sand, ShareOf(turn) * (IsCovered(PlaceOf(turn)) ? 0.2 : 0.8)));
        }
    }
}

void DrawStep(float x, float y, float way, uint colour)
{
    Ui::Line(x - 5, y, x, y - 4 * way, 1.6, colour);
    Ui::Line(x, y - 4 * way, x + 5, y, 1.6, colour);
}

void DrawMark(Map::Mark mark, float top)
{
    float turn   = Math::TurnBetween(Map::heading, mark.bearing);
    float middle = top + StripTall() * 0.5;
    float size   = IsFollowed(mark) ? 24 : Math::Mix(22, 15, Math::Minimum(mark.distance / nearly_far, 1));
    uint  colour = IsFollowed(mark) ? cactus : Ui::Faded(pink_pale, (mark.is_discovered ? 0.95 : 0.45) * ShareOf(turn));
    if (Math::Absolute(turn) > half_view)
    {
        if (IsFollowed(mark))
        {
            Ui::Picture("map_arrow", PlaceOf(turn) + (turn > 0 ? 6 : -24), middle - 9, 18, 18, colour, turn > 0 ? 0 : 180);
        }
        return;
    }
    Ui::Picture(mark.icon, PlaceOf(turn) - size * 0.5, middle - size * 0.5, size, size, colour);
    if (Math::Absolute(mark.height) > storey && mark.distance < nearly_far * 0.25)
    {
        DrawStep(PlaceOf(turn), mark.height > 0 ? top - 3 : top + StripTall() + 3, mark.height > 0 ? 1 : -1, colour);
    }
}

string DistanceOf(Map::Mark mark)
{
    return mark.distance < 1000 ? "" + Math::Round(mark.distance) + " m" : Text::Fixed(mark.distance / 1000, 1) + " km";
}

string CaptionOf(Map::Mark mark)
{
    return (mark.is_waypoint ? "Your mark" : mark.is_discovered ? mark.title : "Undiscovered") + "   " + DistanceOf(mark);
}

void DrawCompass()
{
    float     top     = Ui::height * 0.012;
    float     width   = StripWidth();
    float     nearest = aim;
    Map::Mark aimed;
    Ui::Rectangle((Ui::width - width) * 0.5 - 30, top, width + 60, StripTall(), ground);
    Ui::Rectangle((Ui::width - width) * 0.5 - 30, top + StripTall(), width + 60, 1, Ui::Faded(sand, 0.35));
    Ui::Rectangle(Ui::width * 0.5 - 1, top, 2, StripTall(), 0xffffffe6);
    DrawDirections(top);
    foreach (Map::Mark mark : Map::around)
    {
        float turn = Math::Absolute(Math::TurnBetween(Map::heading, mark.bearing));
        if (!IsShown(mark))
        {
            continue;
        }
        DrawMark(mark, top);
        if (turn < nearest || (IsFollowed(mark) && turn < aim))
        {
            nearest = turn;
            aimed   = mark;
        }
    }
    if (nearest < aim)
    {
        Ui::Centered(Ui::width * 0.5, top + StripTall() + 6, CaptionOf(aimed).upper, IsFollowed(aimed) ? cactus : sand);
    }
}

void OnUpdate()
{
    if (!Input::is_paused && !Input::menu_open && !Dialogue::is_active && !player.is_down)
    {
        DrawCompass();
    }
}
