const float rail_height = 1.08;

Vector3 RightOf(Vector3 looking)
{
    return Vector3(-looking.z, 0, looking.x);
}

void Standing(Strand path, Content::Finish finish, Vector3 foot, float height, float width, float thickness, Vector3 facing)
{
    path.Beam(finish, foot, foot + Vector3(0, height, 0), width, thickness, facing);
}

void ShowPicture(Strand path, Content::Finish finish, Vector3 middle, Vector3 looking, float width, float height)
{
    Vector3 right = RightOf(looking) * (width * 0.5);
    Vector3 up    = Vector3(0, height * 0.5, 0);
    path.Face(finish, middle - right - up, middle + right - up, middle + right + up, middle - right + up);
}

Vector3 AheadIn(Strand path, int index)
{
    Vector3 ahead = path.Level(path.StraightTo(index) - 0.02) - path.Level(path.StraightFrom(index) + 0.02);
    return ahead * (1.0 / Math::Maximum(ahead.length, 0.01));
}

float TurnAfter(Strand path, int index)
{
    if (index < 0 || index + 1 >= path.straights)
    {
        return 0;
    }
    float middle = (path.StraightFrom(index) + path.StraightTo(index)) * 0.5;
    return AheadIn(path, index + 1).Dot(path.Level(middle, 1) - path.Level(middle)) / (1 + AheadIn(path, index).Dot(AheadIn(path, index + 1)));
}

void AddMitred(Content::Finish finish, Strand path, int index, float side, float up, float width, float height)
{
    Vector3 ahead = AheadIn(path, index);
    path.Beam(finish, path.Level(path.StraightFrom(index) + 0.01, side, up + height * 0.5) + ahead * (side * TurnAfter(path, index - 1) - 0.01), path.Level(path.StraightTo(index) - 0.01, side, up + height * 0.5) + ahead * (0.01 - side * TurnAfter(path, index)), width, height);
}

void Lay(Strand path, Content::Finish finish, Vector3 first, Vector3 second, Vector3 third, Vector3 fourth, bool above)
{
    if (((second.z - first.z) * (third.x - first.x) > (second.x - first.x) * (third.z - first.z)) == above)
    {
        path.Face(finish, first, second, third, fourth);
    }
    else
    {
        path.Face(finish, second, first, fourth, third);
    }
}

void LayBend(Strand path, Content::Finish finish, float before, float after, float side, float inner, float up, Vector3 apex, bool above)
{
    Vector3 one   = path.Level(before, side, up);
    Vector3 other = path.Level(after, side, up);
    Lay(path, finish, one, other, path.Level(after, inner, up), path.Level(before, inner, up), above);
    if (apex.length > 0.06)
    {
        Lay(path, finish, one, one + apex, other, (one + other) * 0.5, above);
    }
}

void CloseBend(Part::GalleryDeck given, Strand path, int index, float left, float right)
{
    float turn = TurnAfter(path, index);
    if (Math::Absolute(turn) < 0.004)
    {
        return;
    }
    float   side  = turn > 0 ? left : right;
    float   inner = Math::Minimum((path.Level(path.StraightFrom(index + 1)) - path.Level(path.StraightTo(index))).length / Math::Absolute(turn) * 0.5, path.broad * 0.5) * (turn > 0 ? 1 : -1);
    Vector3 apex  = AheadIn(path, index) * (0.01 - side * turn);
    LayBend(path, given.floor, path.StraightTo(index) - 0.01, path.StraightFrom(index + 1) + 0.01, side, inner, 0, apex, true);
    LayBend(path, given.slab, path.StraightTo(index) - 0.01, path.StraightFrom(index + 1) + 0.01, side, inner, -0.3, apex, false);
}

void AddRail(Part::GalleryDeck given, Strand path, int index, float side, bool solid)
{
    float from  = path.StraightFrom(index);
    float to    = path.StraightTo(index);
    int   posts = Math::Maximum(1, int(Math::Round((to - from) / 2)));
    AddMitred(given.rail, path, index, side, rail_height - 0.08, 0.1, 0.08);
    AddMitred(given.rail, path, index, side, 0.1, 0.05, 0.05);
    AddMitred(solid ? given.panel : given.glass, path, index, side, 0.18, 0.03, rail_height - 0.32);
    for (int post = 0; post < posts; ++post)
    {
        Standing(path, given.rail, path.Level(from + (to - from) * post / posts, side), rail_height - 0.04, 0.07, 0.07, path.Level(to) - path.Level(from));
    }
}

void AddEndRail(Part::GalleryDeck given, Strand path, float at)
{
    Vector3 left  = path.Level(at, path.broad * -0.5);
    Vector3 right = path.Level(at, path.broad * 0.5);
    path.Beam(given.rail, left + Vector3(0, rail_height - 0.04, 0), right + Vector3(0, rail_height - 0.04, 0), 0.1, 0.08);
    path.Beam(given.panel, left + Vector3(0, 0.55, 0), right + Vector3(0, 0.55, 0), 0.03, rail_height - 0.3);
}

void AddShelter(Part::GalleryDeck given, Strand path, float from, float to, float road)
{
    float edge = road * (path.broad * 0.5 - 0.1);
    path.Box(given.roof, from + 0.15, to - 0.15, road * -0.05, 2.78, path.broad * 0.94, 0.09);
    path.Box(given.edge, from + 0.1, to - 0.1, edge, 2.7, 0.1, 0.24);
    path.Box(given.strip, from + 0.4, to - 0.4, edge - road * 0.2, 2.73, 0.06, 0.05);
    path.Box(given.glass, from + 0.2, to - 0.2, edge, 1.25, 0.03, 1.4);
    Standing(path, given.steel, path.Level(from + 0.2, edge), 2.78, 0.1, 0.1, path.Level(to) - path.Level(from));
    Standing(path, given.steel, path.Level(to - 0.2, edge), 2.78, 0.1, 0.1, path.Level(to) - path.Level(from));
}

Content::Finish BoardOf(Part::GalleryDeck given, float chance)
{
    return chance < 0.17 ? given.board_1 : chance < 0.34 ? given.board_2 : chance < 0.5 ? given.board_3 : chance < 0.67 ? given.board_4 : chance < 0.84 ? given.board_5 : given.board_6;
}

Content::Finish PosterOf(Part::GalleryDeck given, float chance)
{
    return chance < 0.25 ? given.poster_1 : chance < 0.5 ? given.poster_2 : chance < 0.75 ? given.poster_3 : given.poster_4;
}

void AddBoard(Part::GalleryDeck given, Strand path, float at, float road, int seed)
{
    float   side    = road * (path.broad * 0.5 + 0.2);
    Vector3 looking = path.Level(at, 0) - path.Level(at, road);
    path.Box(given.steel, at - 1.32, at + 1.32, side, -0.34, 0.16, 1.44);
    ShowPicture(path, BoardOf(given, path.Chance(seed)), path.Level(at, side + road * 0.1, 0.38), looking, 2.5, 1.3);
}

void AddBlade(Part::GalleryDeck given, Strand path, float at, float road, int seed)
{
    float           side   = road * (path.broad * 0.5 + 0.62);
    Vector3         ahead  = path.Level(at + 0.5) - path.Level(at - 0.5);
    Content::Finish poster = PosterOf(given, path.Chance(seed));
    path.Box(given.steel, at - 0.07, at + 0.07, side, -2.35, 0.98, 2.62);
    path.Beam(given.steel, path.Level(at, road * (path.broad * 0.5 - 0.2), -0.2), path.Level(at, side, -0.2), 0.08, 0.08);
    ShowPicture(path, poster, path.Level(at - 0.085, side, -1.04), ahead, 0.86, 2.46);
    ShowPicture(path, poster, path.Level(at + 0.085, side, -1.04), ahead * -1, 0.86, 2.46);
}

bool IsByStairs(Strand path, float from, float to)
{
    for (int index = 0; index < path.straights; ++index)
    {
        if (path.IsResting(index) && Math::Absolute(path.Away((path.StraightFrom(index) + path.StraightTo(index)) * 0.5).y) > 0.5 && from < path.StraightTo(index) + 7 && to > path.StraightFrom(index) - 12.5)
        {
            return true;
        }
    }
    return false;
}

void BuildGalleryDeck(Part::GalleryDeck given, Strand path)
{
    float half = path.broad * 0.5;
    float road = 1;
    for (int index = 0; index < path.straights; ++index)
    {
        float middle = (path.StraightFrom(index) + path.StraightTo(index)) * 0.5;
        if (path.IsResting(index) && Math::Absolute(path.Away(middle).y) < 0.5)
        {
            road = path.Away(middle).Dot(path.Level(middle, 1) - path.Level(middle)) > 0 ? 1 : -1;
            break;
        }
    }
    for (int index = 0; index < path.straights; ++index)
    {
        float from    = path.StraightFrom(index);
        float to      = path.StraightTo(index);
        float middle  = (from + to) * 0.5;
        float leaning = path.IsResting(index) ? path.Away(middle).y : 0.0;
        bool  is_open = Math::Absolute(leaning) > 0.5;
        bool  house   = path.IsResting(index) && leaning > -0.5;
        int   seed    = int(from * 4) + 100;
        path.Box(given.slab, from, to, house ? road * -0.1 : 0.0, -0.3, path.broad + (house ? 0.2 : 0.0), 0.22);
        path.Box(given.floor, from, to, house ? road * -0.1 : 0.0, -0.08, path.broad + (house ? 0.2 : 0.0), 0.08);
        AddMitred(given.edge, path, index, road * half, -0.5, 0.16, is_open ? 0.5 : 0.62);
        AddMitred(given.strip, path, index, road * (half + 0.1), -0.3, 0.05, 0.07);
        CloseBend(given, path, index, -half - (road > 0 ? 0.2 : 0.0), half + (road < 0 ? 0.2 : 0.0));
        if (!is_open)
        {
            AddRail(given, path, index, road * (half - 0.03), path.Chance(seed) < given.solid);
        }
        if (!house)
        {
            AddMitred(given.edge, path, index, road * -half, -0.5, 0.16, 0.62);
            AddMitred(given.steel, path, index, road * -half, -1.05, 0.14, 0.55);
            AddMitred(given.steel, path, index, road * half, -1.05, 0.14, 0.55);
            AddRail(given, path, index, road * -(half - 0.03), path.Chance(seed + 1) < given.solid);
        }
        int pieces = Math::Maximum(1, int(Math::Round((to - from) / 4)));
        for (int piece = 0; piece < pieces; ++piece)
        {
            float at   = from + (to - from) * piece / pieces;
            float next = from + (to - from) * (piece + 1) / pieces;
            path.Beam(given.steel, path.Level(at, -half, -0.4), path.Level(at, half, -0.4), 0.16, 0.2);
            if (house)
            {
                path.Beam(given.steel, path.Level(at, road * -(half - 0.04), -1.25), path.Level(at, road * (half - 0.5), -0.44), 0.13, 0.16);
                Standing(path, given.steel, path.Level(at, road * -(half - 0.04), -1.4), 1.1, 0.24, 0.08, path.Level(at, 1) - path.Level(at));
            }
            if (next - at > 2)
            {
                path.Box(given.light, (at + next) * 0.5 - 0.7, (at + next) * 0.5 + 0.7, 0, -0.34, 0.24, 0.04);
            }
        }
        if (to - from > 3.4 && !is_open)
        {
            if (house && path.Chance(seed + 2) < given.shelter)
            {
                AddShelter(given, path, from, to, road);
            }
            bool stairs = IsByStairs(path, from, to);
            if (!stairs && path.Chance(seed + 3) < given.boards)
            {
                AddBoard(given, path, middle, road, seed + 4);
            }
            else if (!stairs && house && path.Chance(seed + 5) < given.blades)
            {
                AddBlade(given, path, middle, road, seed + 6);
            }
            if (house && !stairs && path.Chance(seed + 7) < given.things)
            {
                float pick = path.Chance(seed + 8);
                if (pick < 0.3)
                {
                    path.Place(given.bench, path.Level(middle, road * (half - 0.55)), path.Yaw(middle) + road * 90);
                }
                else
                {
                    path.Place(pick < 0.48 ? given.thing_1 : pick < 0.65 ? given.thing_2 : pick < 0.82 ? given.thing_3 : given.thing_4, path.Level(middle - 1.1, road * (half - 0.5)), pick * 3600);
                }
            }
        }
    }
    AddEndRail(given, path, 0.05);
    AddEndRail(given, path, path.length - 0.05);
    int lamps = given.lamp_every > 0 ? Math::Maximum(1, int(path.length / given.lamp_every)) : 0;
    for (int lamp = 0; lamp < lamps; ++lamp)
    {
        path.Place(given.lamp, path.Level(path.length * (lamp + 0.5) / lamps, 0, -0.45), path.Yaw(path.length * (lamp + 0.5) / lamps));
    }
}

void AddSlope(Strand path, Content::Finish finish, float from, float to, float side, float up, float width, float height)
{
    path.Beam(finish, path.Level(from, side, up), path.Level(to, side, up), width, height);
}

void BuildGalleryFlight(Part::GalleryFlight given, Strand path)
{
    float   half    = path.broad * 0.5;
    float   top     = path.StraightTo(0);
    float   finish  = path.length;
    Vector3 foot    = path.Level(0);
    Vector3 head    = path.Level(top);
    Vector3 aside   = (path.Level(top * 0.5, 1) - path.Level(top * 0.5)) * half;
    float   road    = path.Away(top * 0.5).Dot(aside) > 0 ? 1 : -1;
    int     steps   = Math::Maximum(1, int(Math::Round((head.y - foot.y) / 0.175)));
    Vector3 forward = Vector3(head.x - foot.x, 0, head.z - foot.z) * (1.0 / steps);
    float   rise    = (head.y - foot.y) / steps;
    for (int step = 0; step < steps; ++step)
    {
        Vector3 middle = foot + forward * (step + 0.5) + Vector3(0, rise * (step + 0.5) - 0.02, 0);
        path.Beam(given.step, middle - aside, middle + aside, forward.length + 0.03, rise + 0.04);
    }
    AddSlope(path, given.steel, 0, top, 0, -0.2, path.broad - 0.05, 0.07);
    AddSlope(path, given.strip, 1, top - 1, 0, -0.225, 0.05, 0.03);
    for (int side = -1; side <= 1; side += 2)
    {
        AddSlope(path, given.edge, 0, top, side * half, -0.02, 0.1, 0.42);
        AddSlope(path, given.strip, 0.3, top - 0.3, side * (half + 0.06), 0, 0.04, 0.06);
        AddSlope(path, given.rail, 0, top, side * half, 1.04, 0.08, 0.08);
        AddSlope(path, given.panel, 0.1, top - 0.1, side * half, 0.6, 0.03, 0.66);
        int posts = Math::Maximum(1, int(Math::Round(top / 1.5)));
        for (int post = 0; post <= posts; ++post)
        {
            Standing(path, given.rail, path.Level(top * post / posts, side * half, 0.1), 0.94, 0.07, 0.07, forward);
        }
    }
    bool goes_on = path.straights > 1 && path.IsResting(1) && Math::Absolute(path.Away((top + finish) * 0.5).y) > 0.5;
    path.Box(given.slab, top, finish, 0, -0.3, path.broad + 0.1, 0.22);
    path.Box(given.floor, top, finish, 0, -0.08, path.broad + 0.1, 0.08);
    path.Box(given.edge, top, finish, road * half, -0.5, 0.16, 0.62);
    path.Box(given.rail, top, finish, road * half, 1, 0.1, 0.08);
    path.Box(given.panel, top, finish, road * half, 0.18, 0.03, 0.76);
    if (!goes_on)
    {
        path.Beam(given.rail, path.Level(finish - 0.05, -half, 1.04), path.Level(finish - 0.05, half, 1.04), 0.1, 0.08);
        path.Beam(given.panel, path.Level(finish - 0.05, -half, 0.56), path.Level(finish - 0.05, half, 0.56), 0.03, 0.76);
    }
    for (int post = 0; given.columns && post < 2; ++post)
    {
        float at = post == 0 ? top + 0.3 : finish - 0.3;
        Vector3 under = path.Level(at, road * (half - 0.2), -0.3);
        Standing(path, given.steel, Vector3(under.x, foot.y - 0.3, under.z), under.y - foot.y + 0.3, 0.22, 0.22, forward);
        Standing(path, given.warning, Vector3(under.x, foot.y - 0.3, under.z), 1.2, 0.3, 0.3, forward);
    }
}
