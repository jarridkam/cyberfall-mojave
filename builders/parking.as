void BuildDriveway(Part::Driveway given, Strand path)
{
    int   grates = int(Math::Maximum(Math::Round(path.length / 0.56), 1));
    float wide   = path.length / grates;
    path.Box(given.frame, 0, path.length, 0, -0.06, 0.5, 0.066);
    for (int grate = 0; grate < grates; ++grate)
    {
        path.Face(given.grate, path.Level(grate * wide + 0.01, 0.21, 0.012), path.Level((grate + 1) * wide - 0.01, 0.21, 0.012), path.Level((grate + 1) * wide - 0.01, -0.21, 0.012), path.Level(grate * wide + 0.01, -0.21, 0.012));
    }
}

void BuildParkingRow(Part::ParkingRow given, Strand path)
{
    int   stalls = int(Math::Maximum(Math::Round(path.length / Math::Maximum(given.stall, 1)), 1));
    float wide   = path.length / stalls;
    for (int stall = 0; stall <= stalls; ++stall)
    {
        float at = Math::Clamped(stall * wide, 0.05, path.length - 0.05);
        path.Box(given.paint, at - 0.05, at + 0.05, given.depth * 0.5, 0, given.depth, 0.012);
    }
    path.Box(given.band, 0, path.length, 0.01, given.band_up, 0.02, given.band_tall);
    for (int stall = 0; stall < stalls; ++stall)
    {
        float middle = (stall + 0.5) * wide;
        path.Box(given.stop, middle - 0.85, middle + 0.85, 0.62, 0, 0.17, 0.11, 0.03);
        path.Box(given.band, middle - 0.24, middle + 0.24, 0.01, given.band_up + given.band_tall + 0.04, 0.02, 0.5);
        path.Write(given.letters, "" + (given.first + stall), middle, 0.02, given.band_up + given.band_tall + 0.12, 0.34, 0.012, given.font);
    }
    float size  = given.band_tall * 0.62;
    float words = Text::Width(given.text, size, given.font) + 2.2;
    int   count = given.text.length > 0 ? int(path.length / words) : 0;
    for (int copy = 0; copy < count; ++copy)
    {
        path.Write(given.letters, given.text, (copy + 0.5) * path.length / count, 0.02, given.band_up + given.band_tall * 0.19, size, 0.014, given.font);
    }
}

void BuildGarageFront(Part::GarageFront given, Strand path)
{
    float ring = given.mark_size * 0.5;
    float high  = given.board_up + given.board_tall * 0.5;
    float wide  = Text::Width(given.text, given.size, given.font);
    float note  = Text::Width(given.clearance, 0.17, given.font) + 0.3;
    path.Box(given.board, given.mark_at - ring - 0.35, given.text_at + wide * 0.5 + 1, 0.025, given.board_up, 0.05, given.board_tall);
    path.Box(given.metal, given.text_at - note * 0.5, given.text_at + note * 0.5, 0.025, 0.04, 0.05, 0.27);
    for (int piece = 0; piece < 24; ++piece)
    {
        float from = piece * 15;
        float to   = from + 16;
        path.Beam(given.letters, path.Level(given.mark_at + Math::Cos(from) * ring, 0.07, high + Math::Sin(from) * ring), path.Level(given.mark_at + Math::Cos(to) * ring, 0.07, high + Math::Sin(to) * ring), 0.06, 0.06, path.Level(0, 1) - path.Level(0, 0));
    }
    path.Write(given.letters, "P", given.mark_at, 0.05, high - ring * 0.62, ring * 1.24, 0.05, given.font);
    path.Write(given.letters, given.text, given.text_at, 0.05, high - given.size * 0.5, given.size, 0.04, given.font);
    path.Write(given.small, given.clearance, given.text_at, 0.05, 0.09, 0.17, 0.015, given.font);
    for (int lamp = 0; lamp < 2; ++lamp)
    {
        float at = given.text_at + (lamp * 2 - 1) * (wide * 0.5 + 0.5);
        path.Box(given.metal, at - 0.13, at + 0.13, 0.13, high - 0.14, 0.16, 0.28, 0.02);
        path.Box(given.light, at - 0.1, at + 0.1, 0.21, high - 0.1, 0.02, 0.2);
        path.Place(given.lamp, path.Level(at, 0.36, high));
    }
}

void BuildGaragePost(Part::GaragePost given, Strand path)
{
    Vector3 foot  = path.Level(0);
    Vector3 up    = Vector3(0, 1, 0);
    Vector3 ahead = Vector3(0, 0, 1);
    float   high  = path.Position(path.length).y - foot.y;
    path.Beam(given.stone, foot, foot + up * high, given.size, given.size, ahead, 0.02);
    path.Beam(given.hazard, foot, foot + up * given.guard, given.size + 0.08, given.size + 0.08, ahead, 0.03);
}

void BuildLowWall(Part::LowWall given, Strand path)
{
    path.Box(given.stone, 0, path.length, 0, 0, path.broad, path.tall, 0.02);
}
