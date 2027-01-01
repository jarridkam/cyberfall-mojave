const float farthest_wall = 4;

void AddArm(Part::Boardwork given, Strand path, float at, float side, float away, float wall_side)
{
    float gap = path.Free(path.Position(at, wall_side, away), path.Position(at, wall_side, away - farthest_wall));
    if (gap < farthest_wall)
    {
        path.Beam(given.back, path.Position(at, wall_side, away - gap - 0.06f), path.Position(at, side, away + 0.02f), 0.14f, 0.14f);
    }
}

void BuildBoardwork(Part::Boardwork given, Strand path)
{
    float half = path.tall * 0.5f;
    float face = path.thickness * 0.5f;
    path.Board(given.back, 0, path.length, -half + 0.05f, half - 0.05f, -face, face);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Board(given.frame, 0, path.length, edge * half, edge * (half - given.rim), -face, face + given.lip);
        if (given.collar > 0)
        {
            path.Board(given.frame, 0, path.length, edge * (half + given.collar), edge * (half - given.rim * 0.4f), -face * 0.6f, face + given.lip * 0.45f);
        }
        path.Board(given.light, given.rim, path.length - given.rim, edge * (half - given.rim), edge * (half - given.rim - 0.05f), face, face + given.lip * 0.6f);
    }
    path.Board(given.frame, 0,                       given.rim,   -half, half, -face, face + given.lip);
    path.Board(given.frame, path.length - given.rim, path.length, -half, half, -face, face + given.lip);
    path.Picture(path.shows, given.rim, path.length - given.rim, -half + given.rim, half - given.rim, face + 0.02f);
    for (int index = 0; index < path.straights; ++index)
    {
        if (!path.IsResting(index))
        {
            continue;
        }
        for (float at = path.StraightFrom(index) + 0.5f; at < path.StraightTo(index); at += 4)
        {
            for (int edge = -1; edge <= 1; edge += 2)
            {
                AddArm(given, path, at, edge * half * 0.6f, -face, edge * half * 0.6f);
            }
            if (path.Free(path.Position(at, half * 0.6f, -face), path.Position(at, half * 0.6f, -face - farthest_wall)) > 0.6f)
            {
                AddArm(given, path, at, -half * 0.6f, -face, half * 0.6f);
            }
        }
    }
}
