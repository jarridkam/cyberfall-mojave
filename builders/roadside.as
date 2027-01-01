void AddOutline(Part::Roadside given, BuildingWall here, Content::Finish finish, float along, float up, float width, float height, float wide, float deep)
{
    here.Box(finish, along - wide, up - wide, width + wide * 2, wide, deep);
    here.Box(finish, along - wide, up + height, width + wide * 2, wide, deep);
    here.Box(finish, along - wide, up, wide, height, deep);
    here.Box(finish, along + width, up, wide, height, deep);
}

void AddWindow(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    int   panes = Math::Maximum(1, int(piece.width / 1.1f + 0.4f));
    float pane  = piece.width / panes;
    here.Window(piece.finish.exists ? piece.finish : given.glass, piece.at, up, piece.width, piece.height, 0.03f);
    AddOutline(given, here, piece.other.exists ? piece.other : given.trim, piece.at, up, piece.width, piece.height, 0.09f, 0.12f);
    for (int bar = 1; bar < panes; ++bar)
    {
        here.Box(piece.other.exists ? piece.other : given.trim, piece.at + bar * pane - 0.03f, up, 0.06f, piece.height, 0.08f);
    }
    if (piece.kind == "shop")
    {
        here.Box(piece.other.exists ? piece.other : given.trim, piece.at, up + piece.height - 0.55f, piece.width, 0.06f, 0.08f);
    }
    if (piece.kind == "window")
    {
        here.Box(given.wood, piece.at - 0.28f, up + piece.height + 0.09f, piece.width + 0.56f, 0.2f, 0.24f);
        here.Box(given.walls_beside, piece.at - 0.16f, up - 0.24f, piece.width + 0.32f, 0.16f, 0.24f);
    }
    if (piece.kind == "barred")
    {
        for (float along = 0.14f; along < piece.width; along += 0.17f)
        {
            here.Box(given.trim, piece.at + along - 0.012f, up, 0.024f, piece.height, 0.03f, 0.14f);
        }
        here.Box(given.trim, piece.at - 0.05f, up + piece.height * 0.5f, piece.width + 0.1f, 0.03f, 0.03f, 0.14f);
        here.Box(given.walls_beside, piece.at - 0.16f, up - 0.24f, piece.width + 0.32f, 0.16f, 0.2f);
    }
}

void AddDoor(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    Content::Finish frame = piece.other.exists ? piece.other : given.trim;
    here.Box(frame, piece.at - 0.14f, 0, 0.14f, up + piece.height + 0.14f, 0.16f);
    here.Box(frame, piece.at + piece.width, 0, 0.14f, up + piece.height + 0.14f, 0.16f);
    here.Box(frame, piece.at, up + piece.height, piece.width, 0.14f, 0.16f);
    here.Box(given.step, piece.at - 0.25f, 0, piece.width + 0.5f, up - 0.01f, 0.45f);
    if (piece.thing.exists)
    {
        here.Box(given.trim, piece.at + piece.width * 0.5f - 0.3f, up + piece.height + 0.3f, 0.6f, 0.1f, 0.3f);
        here.Place(piece.thing, piece.at + piece.width * 0.5f, up + piece.height + 0.22f, 0.2f);
    }
}

void AddGate(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    here.Box(given.trim, piece.at - 0.3f, 0, 0.3f, up + piece.height, 0.24f);
    here.Box(given.trim, piece.at + piece.width, 0, 0.3f, up + piece.height, 0.24f);
    here.Box(given.trim, piece.at - 0.3f, up + piece.height, piece.width + 0.6f, 0.5f, 0.34f);
    for (float stripe = 0.1f; stripe < 1.1f; stripe += 0.4f)
    {
        here.Panel(given.light, piece.at - 0.27f, up + stripe, 0.24f, 0.2f, 0.245f);
        here.Panel(given.light, piece.at + piece.width + 0.03f, up + stripe, 0.24f, 0.2f, 0.245f);
    }
    if (piece.kind == "shutter")
    {
        here.Panel(piece.finish, piece.at, up, piece.width, piece.height, 0.03f);
        for (float slat = 0.3f; slat < piece.height - 0.1f; slat += 0.42f)
        {
            here.Box(piece.finish, piece.at, up + slat, piece.width, 0.05f, 0.06f);
        }
        here.Box(given.trim, piece.at, up, piece.width, 0.12f, 0.09f);
    }
    else
    {
        here.Box(piece.finish, piece.at, up + piece.height - 0.36f, piece.width, 0.36f, 0.1f);
    }
}

void AddAwning(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    float reach = piece.depth;
    here.Slope(piece.finish, piece.at, up, piece.width, 0.42f, reach, 0.06f);
    here.Slope(given.trim, piece.at - 0.02f, up - 0.09f, piece.width + 0.04f, 0.09f, reach + 0.02f, reach + 0.02f, 0);
    int rafters = Math::Maximum(2, int(piece.width / 1.3f));
    for (int rafter = 0; rafter <= rafters; ++rafter)
    {
        here.Box(given.wood, piece.at + 0.06f + rafter * (piece.width - 0.24f) / rafters, up - 0.24f, 0.12f, 0.15f, reach - 0.12f);
    }
    if (piece.posts)
    {
        int posts = Math::Maximum(1, int(piece.width / 3.4f + 0.5f));
        for (int post = 0; post <= posts; ++post)
        {
            float along = piece.at + 0.05f + post * (piece.width - 0.3f) / posts;
            here.Box(given.wood, along, 0, 0.2f, up - 0.38f, 0.2f, reach - 0.34f);
            here.Box(given.wood, along - 0.22f, up - 0.56f, 0.64f, 0.16f, 0.2f, reach - 0.34f);
            here.Box(given.step, along - 0.08f, 0, 0.36f, 0.62f, 0.36f, reach - 0.42f);
        }
        here.Box(given.wood, piece.at, up - 0.4f, piece.width, 0.17f, 0.2f, reach - 0.34f);
    }
}

void AddFlat(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    here.Box(piece.finish, piece.at, up, piece.width, piece.height, piece.depth);
    here.Box(given.trim, piece.at - 0.03f, up + piece.height, piece.width + 0.06f, 0.08f, piece.depth + 0.04f);
    here.Box(given.trim, piece.at - 0.03f, up - 0.06f, piece.width + 0.06f, 0.06f, piece.depth + 0.04f);
    if (piece.other.exists)
    {
        here.Box(piece.other, piece.at, up + piece.height * 0.5f - 0.03f, piece.width, 0.06f, 0.05f, piece.depth);
    }
}

void AddBoard(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    here.Box(given.trim, piece.at - 0.07f, up - 0.07f, piece.width + 0.14f, piece.height + 0.14f, piece.depth);
    here.Picture(piece.finish, piece.at, up, piece.width, piece.height, piece.depth + 0.015f);
    if (piece.other.exists)
    {
        here.Box(piece.other, piece.at - 0.05f, up - 0.13f, piece.width + 0.1f, 0.05f, 0.05f, piece.depth);
        here.Box(piece.other, piece.at - 0.05f, up + piece.height + 0.08f, piece.width + 0.1f, 0.05f, 0.05f, piece.depth);
    }
}

void AddSteppedBand(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    float tread = 0.38f;
    float rise  = piece.height / 5;
    here.Panel(piece.finish, 0, 0, here.width, up + rise, 0.015f);
    here.Panel(piece.other, 0, up + rise, here.width, rise * 0.5f, 0.015f);
    for (float middle = piece.at; middle < here.width; middle += piece.width)
    {
        for (int level = 1; level <= 3; ++level)
        {
            float half = (3.5f - level) * tread;
            float from = Math::Maximum(middle - half, 0);
            float to   = Math::Minimum(middle + half, here.width);
            if (to - from > 0.05f)
            {
                here.Panel(piece.finish, from, up + rise, to - from, level * rise, 0.02f);
                here.Panel(piece.other, from, up + rise + level * rise, to - from, rise * 0.5f, 0.02f);
            }
        }
    }
}

void AddCooler(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    here.Box(piece.finish, piece.at, up, 0.95f, 0.78f, 0.7f);
    here.Box(given.trim, piece.at + 0.09f, up + 0.1f, 0.77f, 0.58f, 0.02f, 0.7f);
    for (int slat = 0; slat < 5; ++slat)
    {
        here.Box(piece.finish, piece.at + 0.11f, up + 0.14f + slat * 0.11f, 0.73f, 0.05f, 0.04f, 0.7f);
    }
    here.Box(given.trim, piece.at + 0.08f, up - 0.09f, 0.07f, 0.09f, 0.62f);
    here.Box(given.trim, piece.at + 0.8f, up - 0.09f, 0.07f, 0.09f, 0.62f);
    here.Box(given.pipe, piece.at + 0.86f, 0, 0.05f, up, 0.07f, 0.04f);
}

void AddMeter(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    here.Box(given.pipe, piece.at, up, 0.5f, 0.75f, 0.2f);
    here.Box(given.trim, piece.at + 0.1f, up + 0.36f, 0.3f, 0.28f, 0.03f, 0.2f);
    for (int line = 0; line < 3; ++line)
    {
        here.Box(given.pipe, piece.at + 0.08f + line * 0.14f, up + 0.75f, 0.05f, here.height - up - 1.1f, 0.08f, 0.02f);
    }
}

void AddVent(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float up)
{
    AddOutline(given, here, given.trim, piece.at, up, piece.width, piece.height, 0.06f, 0.09f);
    for (float slat = 0.02f; slat < piece.height - 0.05f; slat += 0.14f)
    {
        here.Slope(given.pipe, piece.at, up + slat, piece.width, 0.11f, 0.12f, 0.03f);
    }
}

void AddPiece(Part::Roadside given, BuildingWall here, Content::WallPiece piece, float ground)
{
    float up = ground + piece.up;
    if      (piece.kind == "window" || piece.kind == "shop" || piece.kind == "barred") { AddWindow(given, here, piece, up); }
    else if (piece.kind == "door")                                                     { AddDoor(given, here, piece, up); }
    else if (piece.kind == "gate" || piece.kind == "shutter")                          { AddGate(given, here, piece, up); }
    else if (piece.kind == "awning")                                                   { AddAwning(given, here, piece, up); }
    else if (piece.kind == "flat")                                                     { AddFlat(given, here, piece, up); }
    else if (piece.kind == "board")                                                    { AddBoard(given, here, piece, up); }
    else if (piece.kind == "band")                                                     { AddSteppedBand(given, here, piece, up); }
    else if (piece.kind == "cooler")                                                   { AddCooler(given, here, piece, up); }
    else if (piece.kind == "meter")                                                    { AddMeter(given, here, piece, up); }
    else if (piece.kind == "vent")                                                     { AddVent(given, here, piece, up); }
    else if (piece.kind == "picture")                                                  { here.Picture(piece.finish, piece.at, up, piece.width, piece.height, piece.depth); }
    else if (piece.kind == "foot")                                                     { here.Panel(piece.finish, piece.at, 0, piece.width, up + piece.height, piece.depth); }
    else if (piece.kind == "box")                                                      { here.Box(piece.finish, piece.at, up, piece.width, piece.height, piece.depth); }
    else if (piece.kind == "buttress")                                                 { here.Slope(given.walls_beside, piece.at, 0, piece.width, up + piece.height, piece.depth, 0.05f); }
    else if (piece.kind == "words")                                                    { here.Write(piece.finish, piece.words, piece.at, up, piece.height, piece.depth, 0.05f, piece.font); }
    else if (piece.kind == "thing")                                                    { here.Place(piece.thing, piece.at, up, piece.depth); }
}

void AddRoofEdge(Part::Roadside given, BuildingWall here)
{
    here.Box(given.walls_beside, 0, here.height - 0.3f, here.width, 0.3f, 0.07f);
    if (here.width < 3)
    {
        return;
    }
    if (given.beams)
    {
        int beams = Math::Maximum(2, int(here.width / 0.95f));
        for (int beam = 0; beam < beams; ++beam)
        {
            here.Box(given.wood, (beam + 0.5f) * here.width / beams - 0.09f, here.height - given.parapet, 0.18f, 0.18f, 0.5f);
        }
    }
    int spouts = Math::Maximum(1, int(here.width / 6));
    for (int spout = 0; spout < spouts; ++spout)
    {
        here.Box(given.pipe, (spout + 0.5f) * here.width / spouts + 0.3f, here.height - given.parapet + 0.24f, 0.2f, 0.1f, 0.62f);
    }
}

void BuildRoadside(Part::Roadside given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey  = 3.4f;
    float ground = given.ground - here.base;
    AddRoofEdge(given, here);
    if (given.foot.exists)
    {
        here.Panel(given.foot, 0, 0, here.width, ground + given.foot_height, 0.01f);
    }
    for (int index = 0; index < here.record.wall_piece_count; ++index)
    {
        Content::WallPiece piece = here.record.WallPieceAt(index);
        if (Math::Absolute(piece.wall - here.width) < 0.004f)
        {
            AddPiece(given, here, piece, ground);
        }
    }
}
