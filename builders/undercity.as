void Upright(Strand path, Content::Finish finish, float at, float side, float low, float high, float width, float depth, float cut)
{
    path.Beam(finish, path.Level(at, side, low), path.Level(at, side, high), width, depth, path.Level(at, side + 1) - path.Level(at, side), cut);
}

Vector3 SideOf(Strand path, float at, float side, int turn)
{
    Vector3 ahead = path.Level(at + 0.5, side) - path.Level(at - 0.5, side);
    Vector3 right = path.Level(at, side + 1) - path.Level(at, side);
    return turn == 0 ? ahead : turn == 1 ? right : turn == 2 ? ahead * -1 : right * -1;
}

void Flare(Strand path, Content::Finish finish, float at, float side, float low, float high, float foot, float head)
{
    for (int turn = 0; turn < 4; ++turn)
    {
        Vector3 away  = SideOf(path, at, side, turn);
        Vector3 along = Vector3(away.z, 0, -away.x);
        Vector3 below = path.Level(at, side, low) + away * (foot * 0.5);
        Vector3 above = path.Level(at, side, high) + away * (head * 0.5);
        path.Face(finish, below - along * (foot * 0.5), below + along * (foot * 0.5), above + along * (head * 0.5), above - along * (head * 0.5));
    }
}

void Banner(Strand path, Content::Finish finish, float at, float side, float low, float high, float size)
{
    for (int turn = 0; turn < 4; ++turn)
    {
        Vector3 away  = SideOf(path, at, side, turn);
        Vector3 along = Vector3(away.z, 0, -away.x) * (size * 0.5);
        Vector3 below = path.Level(at, side, low) + away * (size * 0.5 + 0.006);
        Vector3 above = path.Level(at, side, high) + away * (size * 0.5 + 0.006);
        path.Face(finish, below - along, below + along, above + along, above - along);
    }
}

void AddColumn(Part::Undercity given, Strand path, float at, float side, int number)
{
    float top  = path.tall;
    float away = side > 0 ? 1.0 : -1.0;
    float size = given.column;
    Upright(path, given.stone, at, side, -0.4, 0.34, size + 0.62, size + 0.62, 0.16);
    Upright(path, given.hazard, at, side, 0.34, 1.12, size + 0.34, size + 0.34, 0.14);
    Upright(path, given.steel, at, side, 1.12, 1.2, size + 0.42, size + 0.42, 0.16);
    Upright(path, given.stone, at, side, 1.2, top - 2.7, size, size, size * 0.2);
    Flare(path, given.stone, at, side, top - 3.3, top - 2.0, size * 0.96, size + 1.5);
    Upright(path, given.stone, at, side, top - 2.02, top - 1.8, size + 1.56, size + 1.56, 0.1);
    if (path.Chance(number + 40) < given.painted)
    {
        Upright(path, given.stone, at, side, 1.22, 3.16, size + 0.06, size + 0.06, 0.02);
        Banner(path, given.band, at, side, 1.24, 3.14, size + 0.06);
    }
    else if (path.Chance(number + 80) < 0.7)
    {
        Upright(path, given.cabinet, at - 0.02, side + away * (size * 0.5 + 0.2), 1.35, 2.35, 0.36, 0.7, 0.04);
        Upright(path, given.steel, at - 0.02, side + away * (size * 0.5 + 0.2), 2.35, 2.42, 0.42, 0.76, 0.04);
        Upright(path, given.light, at + 0.16, side + away * (size * 0.5 + 0.385), 2.08, 2.16, 0.02, 0.1, 0);
        for (int turn = 0; turn < 3; turn += 2)
        {
            Vector3 looking = SideOf(path, at - 0.02, side, turn);
            Vector3 along   = Vector3(looking.z, 0, -looking.x) * 0.14;
            Vector3 foot    = path.Level(at - 0.02, side + away * (size * 0.5 + 0.2), 1.62) + looking * 0.356;
            path.Face(given.grille, foot - along, foot + along, foot + along + Vector3(0, 0.46, 0), foot - along + Vector3(0, 0.46, 0));
        }
        Upright(path, given.pipe, at - 0.02, side + away * (size * 0.5 + 0.12), 0.9, 1.36, 0.09, 0.09, 0.045);
        for (float offset = -0.2; offset < 0.3; offset += 0.2)
        {
            Upright(path, given.pipe, at + offset, side + away * (size * 0.5 + 0.12), 2.4, top - 2.1, 0.07, 0.07, 0.035);
        }
    }
    string words = "C-" + (number < 10 ? "0" : "") + number;
    float  plate = Text::Width(words, 0.26, given.font) + 0.2;
    path.Box(given.steel, at - plate * 0.5, at + plate * 0.5, side + away * (size * 0.5 + 0.08), 3.24, 0.21, 0.4);
    path.Write(given.letters, words, at, side + away * (size * 0.5 + 0.195), 3.31, 0.26, 0.02, given.font);
    for (float end = -1; end < 2; end += 2)
    {
        path.Beam(given.steel, path.Level(at + end * (plate * 0.5 - 0.06), side + away * (size * 0.5 - 0.02), 3.44), path.Level(at + end * (plate * 0.5 - 0.06), side + away * (size * 0.5 + 0.17), 3.44), 0.05, 0.3);
    }
    Upright(path, given.steel, at, side - away * (size * 0.5 + 0.05), 2.6, top - 3.5, 0.1, 0.24, 0.02);
    Upright(path, given.light, at, side - away * (size * 0.5 + 0.11), 2.75, top - 3.65, 0.03, 0.11, 0);
}

void AddLamp(Part::Undercity given, Strand path, float at, float side, float up)
{
    path.Box(given.steel, at - 1.05, at + 1.05, side, up, 0.42, 0.2, 0.07);
    path.Box(given.light, at - 0.92, at + 0.92, side, up - 0.03, 0.24, 0.05);
    for (float offset = -0.7; offset < 0.8; offset += 1.4)
    {
        Upright(path, given.steel, at + offset, side, up + 0.2, path.tall - 1.1, 0.05, 0.05, 0);
    }
    path.Place(given.lamp, path.Level(at, side, up - 0.12), path.Yaw(at));
}

void AddSkylight(Part::Undercity given, Strand path, float at, float side)
{
    float up = path.tall - 1.12;
    path.Box(given.steel, at - 1.45, at + 1.45, side, up, 1.9, 0.1);
    Vector3 ahead = (path.Level(at + 0.5, side) - path.Level(at - 0.5, side)) * 1.3;
    Vector3 right = (path.Level(at, side + 1) - path.Level(at, side)) * 0.8;
    Vector3 under = path.Level(at, side, up - 0.012);
    path.Face(given.glass, under - ahead + right, under + ahead + right, under + ahead - right, under - ahead - right);
    path.Face(given.glass, under - ahead - right, under + ahead - right, under + ahead + right, under - ahead + right);
    path.Place(given.sky_lamp, path.Level(at, side, up - 0.25), path.Yaw(at));
}

void AddPipe(Part::Undercity given, Strand path, Content::Finish finish, float side, float up, float size, float every)
{
    path.Box(finish, 0.5, path.length - 0.5, side, up, size, size, size * 0.5);
    Upright(path, finish, 0.5, side, up + size * 0.1, path.tall - 1.0, size, size, size * 0.5);
    Upright(path, finish, path.length - 0.5, side, up + size * 0.1, path.tall - 1.0, size, size, size * 0.5);
    for (float at = every * 0.5; at < path.length; at += every)
    {
        path.Box(given.steel, at - 0.09, at + 0.09, side, up - 0.03, size + 0.06, size + 0.06, size * 0.5);
        Upright(path, given.steel, at, side, up + size, path.tall - 1.1, 0.04, 0.04, 0);
    }
}

void AddDuct(Part::Undercity given, Strand path, float side)
{
    float up   = path.tall - 2.78;
    float away = side > 0 ? -1.0 : 1.0;
    path.Box(given.duct, 0.4, path.length - 0.4, side, up, 1.05, 0.72);
    Upright(path, given.duct, 0.8, side, up + 0.02, path.tall - 1.0, 0.8, 1.03, 0);
    Upright(path, given.duct, path.length - 0.8, side, up + 0.02, path.tall - 1.0, 0.8, 1.03, 0);
    for (float at = 1; at < path.length - 1; at += 2)
    {
        path.Box(given.steel, at - 0.04, at + 0.04, side, up - 0.03, 1.12, 0.78);
        if (path.Chance(int(at) + 700) < 0.24)
        {
            Vector3 looking = path.Level(at, 0) - path.Level(at, away);
            Vector3 along   = Vector3(-looking.z, 0, looking.x) * 0.42;
            Vector3 foot    = path.Level(at + 1, side + away * 0.532, up + 0.06);
            path.Face(given.grille, foot - along, foot + along, foot + along + Vector3(0, 0.6, 0), foot - along + Vector3(0, 0.6, 0));
        }
    }
    for (float at = 3; at < path.length; at += 6)
    {
        Upright(path, given.steel, at, side - 0.5, up, path.tall - 1.1, 0.05, 0.05, 0);
        Upright(path, given.steel, at, side + 0.5, up, path.tall - 1.1, 0.05, 0.05, 0);
    }
}

void AddTray(Part::Undercity given, Strand path, float side)
{
    float up = path.tall - 2.42;
    path.Box(given.steel, 0, path.length, side - 0.28, up, 0.03, 0.12);
    path.Box(given.steel, 0, path.length, side + 0.28, up, 0.03, 0.12);
    for (int line = 0; line < 4; ++line)
    {
        path.Box(line == 1 ? given.cable : given.rubber, 0, path.length, side - 0.2 + line * 0.13, up + 0.03, 0.07, 0.07, 0.035);
    }
    for (float at = 0.75; at < path.length; at += 1.5)
    {
        path.Box(given.steel, at - 0.03, at + 0.03, side, up, 0.56, 0.03);
    }
    for (float at = 2; at < path.length; at += 4)
    {
        Upright(path, given.steel, at, side - 0.28, up + 0.1, path.tall - 1.0, 0.03, 0.03, 0);
        Upright(path, given.steel, at, side + 0.28, up + 0.1, path.tall - 1.0, 0.03, 0.03, 0);
    }
}

void AddCrossBeam(Part::Undercity given, Strand path, float at, float low, float width, float height, float cut)
{
    path.Beam(given.stone, path.Level(at, -path.broad * 0.5, low + height * 0.5), path.Level(at, path.broad * 0.5, low + height * 0.5), width, height, Vector3(0, 1, 0), cut);
}

const float crossing_room = 5.4;

void BuildUndercity(Part::Undercity given, Strand path)
{
    float top  = path.tall;
    float half = path.broad * 0.5;
    float kerb = half - given.inset;
    float lamp = Math::Minimum(top - 2.2, given.lamp_up);
    int   bays = Math::Maximum(1, int(Math::Round((path.length - crossing_room * 2) / Math::Maximum(given.every, 4))));
    float first = Math::Minimum(crossing_room, path.length * 0.5);
    float bay   = (path.length - first * 2) / bays;
    path.Box(given.soffit, 0, path.length, 0, top - 1.06, half * 2, 0.12);
    for (float side = -1; side < 2; side += 2)
    {
        path.Box(given.stone, 0, path.length, side * kerb, top - 1.82, 0.62, 0.78, 0.08);
        path.Box(given.line, 0, path.length, side * (kerb - 0.32), top - 1.5, 0.03, 0.12);
    }
    for (int number = 0; number <= bays; ++number)
    {
        float at = first + number * bay;
        AddCrossBeam(given, path, at, top - 1.8, 0.8, 0.76, 0.1);
        if (given.column > 0 && kerb > 2 && path.length > crossing_room * 2)
        {
            AddColumn(given, path, at, kerb, number * 2 + 1);
            AddColumn(given, path, at, -kerb, number * 2 + 2);
        }
        if (number == bays || bay < 1)
        {
            break;
        }
        for (int rib = 1; rib < 4; ++rib)
        {
            AddCrossBeam(given, path, at + bay * rib / 4, top - 1.42, 0.3, 0.38, 0.05);
        }
        AddLamp(given, path, at + bay * 0.25, number % 2 == 0 ? kerb * 0.37 : kerb * -0.37, lamp);
        AddLamp(given, path, at + bay * 0.75, number % 2 == 0 ? kerb * -0.37 : kerb * 0.37, lamp);
        AddSkylight(given, path, at + bay * 0.375, number % 2 == 0 ? half - 1.35 : 1.35 - half);
        AddSkylight(given, path, at + bay * 0.625, number % 2 == 0 ? half - 1.35 : 1.35 - half);
    }
    for (float edge = 0.6; edge < path.length; edge += Math::Maximum(path.length - 1.2, 1))
    {
        AddCrossBeam(given, path, edge, top - 1.8, 0.8, 0.76, 0.1);
        AddLamp(given, path, edge < first ? first * 0.5 : path.length - first * 0.5, edge < first ? kerb * 0.37 : kerb * -0.37, lamp);
    }
    AddPipe(given, path, given.pipe, half - 0.5, top - 2.9, 0.46, 6);
    AddPipe(given, path, given.other_pipe, half - 0.98, top - 2.8, 0.28, 6);
    AddPipe(given, path, given.steel, half - 0.92, top - 2.42, 0.16, 3);
    AddPipe(given, path, given.other_pipe, half - 0.66, top - 2.36, 0.11, 3);
    AddDuct(given, path, 0.72 - half);
    AddTray(given, path, 0.25);
}

const float farthest_deck = 12;
const float farthest_wall = 3;

void BuildHungSign(Part::HungSign given, Strand path)
{
    float half = path.tall * 0.5;
    path.Box(given.metal, 0, path.length, 0, 0, 0.26, path.tall, 0.05);
    path.Box(given.light, 0.1, path.length - 0.1, 0, -0.04, 0.12, 0.05);
    path.Box(given.line, 0.02, path.length - 0.02, 0, path.tall - 0.1, 0.28, 0.05);
    if (given.on_wall)
    {
        Vector3 away  = path.Level(0) - path.Level(1);
        Vector3 upper = path.Level(0, 0, path.tall - 0.16);
        Vector3 lower = path.Level(0, 0, 0.16);
        float   gap   = Math::Maximum(path.Free(upper, upper + away * farthest_wall), path.Free(lower, lower + away * farthest_wall));
        gap           = gap < farthest_wall ? gap : 0.5;
        path.Beam(given.metal, upper + away * gap, path.Level(0.3, 0, path.tall - 0.16), 0.12, 0.12, Vector3(0, 1, 0), 0);
        path.Beam(given.metal, lower + away * gap, path.Level(0.3, 0, 0.16), 0.12, 0.12, Vector3(0, 1, 0), 0);
        path.Beam(given.metal, path.Level(0, 0, -0.1) + away * (gap - 0.05), path.Level(0, 0, path.tall + 0.1) + away * (gap - 0.05), 0.4, 0.1, away, 0.02);
    }
    for (float at = 0.3; !given.on_wall && at < path.length; at += Math::Maximum(path.length - 0.6, 0.5))
    {
        Vector3 top   = path.Level(at, 0, path.tall - 0.02);
        float   above = path.Free(top, top + Vector3(0, farthest_deck, 0));
        if (above < farthest_deck)
        {
            Upright(path, given.metal, at, 0, path.tall - 0.02, path.tall + above, 0.06, 0.06, 0);
            Upright(path, given.metal, at, 0, path.tall + above - 0.1, path.tall + above, 0.2, 0.2, 0);
        }
        else
        {
            Upright(path, given.metal, at, 0, -path.Free(path.Level(at, 0, 0), path.Level(at, 0, -farthest_deck)) - 0.1, path.tall, 0.12, 0.12, 0.02);
        }
    }
    for (float side = given.both ? -1 : 1; side < 2; side += 2)
    {
        Vector3 away  = path.Level(half, side) - path.Level(half, 0);
        Vector3 along = Vector3(away.z, 0, -away.x);
        bool    left  = along.Dot(path.Level(1) - path.Level(0)) > 0;
        float   place = left ? half : path.length - half;
        Vector3 foot  = path.Level(place, side * 0.136, 0.08);
        Vector3 rise  = Vector3(0, path.tall - 0.22, 0);
        path.Face(path.shows, foot - along * (half - 0.11), foot + along * (half - 0.11), foot + along * (half - 0.11) + rise, foot - along * (half - 0.11) + rise);
        float   size  = Math::Minimum(given.size, (path.length - path.tall - 0.16) / Math::Maximum(Text::Width(given.text, 1, given.font), 0.1));
        path.Write(given.letters, given.text, left ? (path.length + path.tall) * 0.5 - 0.04 : (path.length - path.tall) * 0.5 + 0.04, side * 0.14, (path.tall - 0.1 - size) * 0.5, size, 0.02, given.font);
    }
}

void BuildLitBarrier(Part::LitBarrier given, Strand path)
{
    int   pieces = Math::Maximum(1, int(Math::Round(path.length / 3)));
    float step   = path.length / pieces;
    for (int piece = 0; piece < pieces; ++piece)
    {
        float from = piece * step + 0.02;
        float to   = (piece + 1) * step - 0.02;
        path.Box(given.stone, from, to, 0, -0.6, 0.72, 0.82, 0.03);
        path.Box(given.stone, from, to, 0, 0.2, 0.56, 0.24, 0.06);
        path.Box(given.stone, from, to, 0, 0.4, 0.36, 0.62, 0.07);
        path.Box(given.steel, from + 0.02, to - 0.02, 0, 1.0, 0.24, 0.05);
        path.Box(given.steel, (from + to) * 0.5 - 0.42, (from + to) * 0.5 + 0.42, 0, 0.6, 0.38, 0.2, 0.02);
        path.Box(given.light, (from + to) * 0.5 - 0.34, (from + to) * 0.5 + 0.34, 0, 0.65, 0.4, 0.1);
    }
    Upright(path, given.hazard, 0.19, 0, -0.6, 1.04, 0.44, 0.78, 0.09);
    Upright(path, given.hazard, path.length - 0.19, 0, -0.6, 1.04, 0.44, 0.78, 0.09);
}

void BuildMarketStall(Part::MarketStall given, Strand path)
{
    float   length = path.length;
    Vector3 upward = Vector3(0, 1, 0);
    for (float side = -1.05; side < 1.2; side += 2.1)
    {
        for (float at = 0.06; at < length; at += Math::Maximum(length - 0.12, 0.5))
        {
            Upright(path, given.steel, at, side, 0, side < 0 ? 2.42 : 2.72, 0.07, 0.07, 0);
        }
    }
    path.Beam(given.roof, path.Level(length * 0.5, -1.5, 2.36), path.Level(length * 0.5, 1.3, 2.82), length + 0.4, 0.05, upward, 0);
    for (float at = 0.06; at < length; at += Math::Maximum(length - 0.12, 0.5))
    {
        path.Beam(given.steel, path.Level(at, -1.5, 2.31), path.Level(at, 1.3, 2.77), 0.05, 0.05, upward, 0);
    }
    path.Box(given.board, -0.2, length + 0.2, -1.52, 2.06, 0.05, 0.36, 0);
    path.Box(given.trim, -0.2, length + 0.2, -1.55, 2.02, 0.05, 0.05, 0);
    path.Box(given.sheet, 0.1, length - 0.1, 1.08, 0.1, 0.04, 2.3, 0);
    path.Box(given.light, 0.4, length - 0.4, -0.2, 2.44, 0.07, 0.05, 0);
    path.Place(given.lamp, path.Level(length * 0.5, -0.3, 2.34), path.Yaw(length * 0.5));
    if (given.text.length > 0)
    {
        path.Write(given.letters, given.text, length * 0.5, -1.56, 2.13, 0.21, 0.02, given.font);
    }
    if (given.counter.exists)
    {
        path.Box(given.counter, 0.12, length - 0.12, -0.71, 0, 0.48, 0.84, 0.03);
        path.Box(given.trim, 0.14, length - 0.14, -0.96, 0.62, 0.02, 0.05, 0);
        path.Box(given.steel, 0.06, length - 0.06, -0.71, 0.84, 0.62, 0.05, 0.01);
    }
}
