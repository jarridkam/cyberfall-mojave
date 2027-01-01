void DeckBeam(Strand path, Content::Finish finish, float at, float side, float low, float high, float width, float depth, float cut)
{
    path.Beam(finish, path.Level(at, side, low), path.Level(at, side, high), width, depth, path.Level(at, side + 1) - path.Level(at, side), cut);
}

void EdgePiece(Part::DeckEdge given, Strand path, float from, float to)
{
    path.Box(given.concrete, from, to, 0.22, -0.02, 0.5, given.curb + 0.02, 0.03);
    path.Box(given.panel, from, to, -0.1, -given.depth, 0.16, given.depth - 0.02, 0.02);
    path.Box(given.steel, from, to, -0.2, -0.3, 0.14, 0.2, 0.04);
    path.Box(given.steel, from, to, -0.2, -given.depth, 0.16, 0.16, 0.04);
    if (to - from > 1)
    {
        path.Box(given.light, from + 0.2, to - 0.2, -0.24, -given.depth + 0.2, 0.05, 0.06);
    }
    int   ribs = Math::Maximum(1, int(Math::Round((to - from) / Math::Maximum(given.every, 1))));
    float step = (to - from) / ribs;
    for (int rib = 0; rib <= ribs; ++rib)
    {
        DeckBeam(path, given.steel, Math::Minimum(Math::Maximum(from + rib * step, from + 0.12), Math::Maximum(to - 0.12, from + 0.12)), -0.21, -given.depth + 0.1, -0.15, 0.16, 0.14, 0.03);
        if (rib < ribs && rib % 3 == 1)
        {
            float drain = from + step * (rib + 0.5);
            path.Beam(given.drain, path.Level(drain, 0.1, -given.depth * 0.62), path.Level(drain, -0.62, -given.depth * 0.72), 0.16, 0.16, Vector3(0, 1, 0), 0.08);
        }
    }
}

void BuildDeckEdge(Part::DeckEdge given, Strand path)
{
    for (int piece = 0; piece < path.straights; ++piece)
    {
        EdgePiece(given, path, path.StraightFrom(piece), path.StraightTo(piece));
    }
}

void RailPiece(Part::DeckRail given, Strand path, float from, float to)
{
    path.Box(given.metal, from, to, 0.2, given.height - 0.09, 0.09, 0.09, 0.045);
    path.Box(given.foot, from, to, 0.2, 0.2, 0.06, 0.06, 0.02);
    if (to - from > 0.3)
    {
        path.Box(given.panel, from + 0.06, to - 0.06, 0.2, 0.3, 0.025, given.height - 0.48);
    }
    int posts = Math::Maximum(1, int(Math::Round((to - from) / Math::Maximum(given.every, 0.6))));
    for (int post = 0; post <= posts; ++post)
    {
        float at = Math::Minimum(Math::Maximum(from + (to - from) * post / posts, from + 0.05), Math::Maximum(to - 0.05, from + 0.05));
        DeckBeam(path, given.metal, at, 0.2, 0, given.height - 0.05, 0.08, 0.08, 0.02);
        DeckBeam(path, given.foot, at, 0.2, 0, 0.07, 0.24, 0.24, 0.03);
    }
}

void BuildDeckRail(Part::DeckRail given, Strand path)
{
    for (int piece = 0; piece < path.straights; ++piece)
    {
        RailPiece(given, path, path.StraightFrom(piece), path.StraightTo(piece));
    }
}

void BuildDeckPost(Part::DeckPost given, Strand path)
{
    Vector3 foot  = path.Position(0);
    Vector3 head  = path.Position(path.length);
    Vector3 ahead = Vector3(0, 0, 1);
    Vector3 up    = Vector3(0, 1, 0);
    path.Beam(given.stone, foot - up * 0.4, foot + up * 0.3, given.size + 0.5, given.size + 0.5, ahead, 0.14);
    path.Beam(given.hazard, foot + up * 0.3, foot + up * 1.1, given.size + 0.12, given.size + 0.12, ahead, 0.12);
    path.Beam(given.stone, foot + up * 1.1, head - up * 0.9, given.size, given.size, ahead, given.size * 0.2);
    path.Beam(given.steel, head - up * 0.9, head - up * 0.72, given.size + 0.3, given.size + 0.3, ahead, 0.08);
    path.Beam(given.stone, head - up * 0.72, head + up * 0.05, given.size + 1.3, given.size + 1.3, ahead, 0.2);
}

void GuardPiece(Part::KerbGuard given, Strand path, float from, float to)
{
    path.Box(given.stone, from, to, 0, 0, given.wide, given.low, 0.05);
    path.Box(given.light, from + 0.35, to - 0.35, 0, given.low * 0.55, given.wide + 0.02, 0.06);
    path.Box(given.metal, from + 0.12, to - 0.12, 0, given.high - 0.08, 0.08, 0.08, 0.04);
    path.Box(given.metal, from + 0.12, to - 0.12, 0, (given.high + given.low) * 0.5 - 0.03, 0.06, 0.06, 0.03);
    int posts = Math::Maximum(1, int(Math::Round((to - from) / Math::Maximum(given.every, 0.6))));
    for (int post = 0; post <= posts; ++post)
    {
        DeckBeam(path, given.metal, from + 0.16 + (to - from - 0.32) * post / posts, 0, given.low - 0.03, given.high - 0.04, 0.08, 0.08, 0.02);
    }
    path.Box(given.hazard, from, from + 0.3, 0, 0, given.wide + 0.05, given.low + 0.03, 0.05);
    path.Box(given.hazard, to - 0.3, to, 0, 0, given.wide + 0.05, given.low + 0.03, 0.05);
}

void BuildKerbGuard(Part::KerbGuard given, Strand path)
{
    int   pieces = given.gate_every > 2 ? Math::Maximum(1, int(Math::Round(path.length / given.gate_every))) : 1;
    float step   = path.length / pieces;
    for (int piece = 0; piece < pieces; ++piece)
    {
        float from = piece * step + (piece > 0 ? given.gate * 0.5 : 0.0);
        float to   = (piece + 1) * step - (piece + 1 < pieces ? given.gate * 0.5 : 0.0);
        if (to - from > 1)
        {
            GuardPiece(given, path, from, to);
        }
    }
}
