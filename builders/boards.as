void build_boardwork(part::boardwork given, strand path)
{
    float half = path.tall * 0.5f;
    float face = path.thickness * 0.5f;
    path.board(given.back, 0, path.length, -half + 0.05f, half - 0.05f, -face, face);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.board(given.frame, 0, path.length, edge * half, edge * (half - given.rim), -face, face + given.lip);
        if (given.collar > 0)
        {
            path.board(given.frame, 0, path.length, edge * (half + given.collar), edge * (half - given.rim * 0.4f), -face * 0.6f, face + given.lip * 0.45f);
        }
        path.board(given.light, given.rim, path.length - given.rim, edge * (half - given.rim), edge * (half - given.rim - 0.05f), face, face + given.lip * 0.6f);
    }
    path.board(given.frame, 0,                       given.rim,   -half, half, -face, face + given.lip);
    path.board(given.frame, path.length - given.rim, path.length, -half, half, -face, face + given.lip);
    path.picture(path.shows, given.rim, path.length - given.rim, -half + given.rim, half - given.rim, face + 0.02f);
    for (int index = 0; index < path.straights; ++index)
    {
        if (!path.is_resting(index))
        {
            continue;
        }
        for (float at = path.straight_from(index) + 0.5f; at < path.straight_to(index); at += 4)
        {
            for (int edge = -1; edge <= 1; edge += 2)
            {
                path.beam(given.back, path.position(at, edge * half * 0.6f, -face - path.gap - 0.1f), path.position(at, edge * half * 0.6f, -face + 0.02f), 0.16f, 0.16f);
            }
        }
    }
}
