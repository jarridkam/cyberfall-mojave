#include "../shared/oasis.as"

const float half_view  = 80;
const float fading     = 18;
const float aim        = 5;
const float nearly_far = 400;
const float covering   = 28;
const float storey     = 3.5;

const uint sand  = 0xe8deccff;
const uint north = 0xebb96eff;

bool IsShown(Map::Mark mark)
{
    return !mark.is_inside && !mark.is_quest;
}

float StripTall()
{
    return Ui::height * 0.036;
}

float StripWidth()
{
    return Math::Clamped(Ui::height * 0.56, 200, ThirdWide() - 84);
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

bool IsCovered(float place, float nearer)
{
    foreach (Map::Mark mark : Map::around)
    {
        if (IsShown(mark) && Math::Absolute(PlaceOf(Math::TurnBetween(Map::heading, mark.bearing)) - place) < nearer)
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
        if (IsCovered(PlaceOf(turn), letter == "" ? covering * 0.5 : covering))
        {
            continue;
        }
        if (letter == "")
        {
            Ui::Rectangle(PlaceOf(turn), top + StripTall() * 0.5 - 4, 1, 8, Ui::Faded(sand, ShareOf(turn) * 0.45));
        }
        else
        {
            Ui::Text(PlaceOf(turn) - Ui::TextWidth(letter) * 0.5, top + (StripTall() - Ui::line_height) * 0.5, letter, Ui::Faded(angle == 0 ? north : sand, ShareOf(turn) * 0.8));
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
    float size   = mark.is_waypoint ? 24 : Math::Mix(22, 15, Math::Minimum(mark.distance / nearly_far, 1));
    uint  colour = mark.is_waypoint ? amber : Ui::Faded(amber, (mark.is_discovered ? 0.95 : 0.6) * ShareOf(turn));
    if (Math::Absolute(turn) > half_view)
    {
        if (mark.is_waypoint)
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
    return (mark.is_waypoint ? "Your mark" : mark.is_discovered ? mark.title : mark.kind != "" ? mark.kind : "Undiscovered") + "   " + DistanceOf(mark) + (mark.more > 0 ? "   +" + mark.more : "");
}

void DrawCompass()
{
    float     top     = Ui::height * 0.03;
    float     width   = StripWidth();
    float     nearest = aim;
    Map::Mark aimed;
    Bracket((Ui::width - width) * 0.5 - 30, top, width + 60, StripTall());
    Ui::Rectangle(Ui::width * 0.5 - 1, top + StripTall() - 5, 2, 8, amber);
    DrawDirections(top);
    foreach (Map::Mark mark : Map::around)
    {
        float turn = Math::Absolute(Math::TurnBetween(Map::heading, mark.bearing));
        if (!IsShown(mark))
        {
            continue;
        }
        DrawMark(mark, top);
        if (turn < nearest || (mark.is_waypoint && turn < aim))
        {
            nearest = turn;
            aimed   = mark;
        }
    }
    if (nearest < aim)
    {
        string caption = Fitted(CaptionOf(aimed).upper, ThirdWide() - 24);
        Ui::Claim((Ui::width - Ui::TextWidth(caption)) * 0.5, top + StripTall() + 6, Ui::TextWidth(caption), Ui::line_height);
        Ui::Centered(Ui::width * 0.5, top + StripTall() + 6, caption, aimed.is_waypoint ? amber : sand);
    }
}

void OnUpdate()
{
    if (!IsBusy())
    {
        DrawCompass();
    }
}
