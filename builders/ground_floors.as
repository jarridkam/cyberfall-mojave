Content::Finish Chosen(Content::Finish first, Content::Finish second, Content::Finish third, float chance)
{
    return chance < 0.34 || !second.exists ? first : chance < 0.67 || !third.exists ? second : third;
}

Content::Finish DoorOf(Part::GroundFloor given, BuildingWall here, int seed)
{
    return here.Chance(seed) < 0.5 ? Chosen(given.door_1, given.door_2, given.door_3, here.Chance(70)) : Chosen(given.door_4, given.door_2, given.door_1, here.Chance(71));
}

Content::Finish GateOf(Part::GroundFloor given, BuildingWall here)
{
    return Chosen(given.gate_1, given.gate_2, given.gate_3, here.Chance(72));
}

Content::Finish FootOf(Part::GroundFloor given, BuildingWall here)
{
    return Chosen(given.foot_1, given.foot_2, given.foot_3, here.Chance(73));
}

Content::Prototype GreenOf(Part::GroundFloor given, BuildingWall here, int seed)
{
    return here.Chance(seed) < 0.4 ? given.green_1 : here.Chance(seed) < 0.7 ? given.green_2 : given.green_3;
}

void AddWall(Part::GroundFloor given, BuildingWall here, float from, float width, float up, float height)
{
    if (width < 0.02 || height < 0.02)
    {
        return;
    }
    here.Box(here.walls, from, up, width, height, 0.3, here.depth - 0.3);
    if (up < 0.05 && height >= given.plinth)
    {
        here.Box(FootOf(given, here), from, 0, width, given.plinth, 0.05, here.depth);
        here.Box(given.trim, from, given.plinth, width, 0.05, 0.07, here.depth);
    }
}

void AddWallAround(Part::GroundFloor given, BuildingWall here, float from, float width, float left, float wide, float low, float high)
{
    AddWall(given, here, from, left - from, 0, here.height);
    AddWall(given, here, left + wide, from + width - left - wide, 0, here.height);
    AddWall(given, here, left, wide, 0, low);
    AddWall(given, here, left, wide, high, here.height - high);
}

void AddRecess(Part::GroundFloor given, BuildingWall here, float from, float width, float left, float wide, float high)
{
    AddWallAround(given, here, from, width, left, wide, 0, high);
    here.Box(here.walls, left - 0.3, 0, 0.3, high, here.depth - 0.3);
    here.Box(here.walls, left + wide, 0, 0.3, high, here.depth - 0.3);
    here.Box(here.walls, left, high, wide, 0.2, here.depth - 0.3);
}

void AddLamp(Part::GroundFloor given, BuildingWall here, float along, float up, float ahead)
{
    here.Box(given.trim, along - 0.17, up + 0.16, 0.34, 0.05, 0.26, ahead);
    here.Box(given.trim, along - 0.05, up - 0.05, 0.1, 0.24, 0.08, ahead);
    here.Box(given.light, along - 0.13, up + 0.1, 0.26, 0.06, 0.18, ahead + 0.05);
    here.Place(given.lamp, along, up, ahead + 0.34);
}

void AddConduit(Part::GroundFloor given, BuildingWall here, float along, float up, float top, float ahead)
{
    here.Box(given.steel, along - 0.025, up, 0.05, top - up, 0.05, ahead + 0.02);
    for (float clip = up + 0.5; clip < top; clip += 1.1)
    {
        here.Box(given.trim, along - 0.05, clip, 0.1, 0.04, 0.08, ahead);
    }
}

void AddWindow(Part::GroundFloor given, BuildingWall here, Content::Finish glass, float along, float up, float width, float height, int seed, bool barred)
{
    float face = here.depth - 0.2;
    here.Picture(glass, along, up, width, height, face);
    here.Box(given.trim, along, up, 0.06, height, 0.08, face);
    here.Box(given.trim, along + width - 0.06, up, 0.06, height, 0.08, face);
    here.Box(given.trim, along, up, width, 0.06, 0.08, face);
    here.Box(given.trim, along, up + height - 0.06, width, 0.06, 0.08, face);
    if (here.Chance(seed) < 0.5)
    {
        here.Box(given.trim, along + width * 0.5 - 0.025, up, 0.05, height, 0.07, face);
    }
    else
    {
        here.Box(given.trim, along, up + height * 0.5 - 0.03, width, 0.06, 0.07, face);
    }
    here.Box(given.concrete, along - 0.1, up - 0.09, width + 0.2, 0.09, 0.3, here.depth - 0.18);
    here.Box(given.concrete, along - 0.08, up + height, width + 0.16, 0.12, 0.07, here.depth);
    if (barred)
    {
        int count = Math::Maximum(3, int(width / 0.14));
        for (int bar = 0; bar <= count; ++bar)
        {
            here.Box(given.dark, along + 0.02 + bar * (width - 0.06) / count, up + 0.02, 0.022, height - 0.04, 0.022, here.depth + 0.02);
        }
        for (int rail = 0; rail < 3; ++rail)
        {
            here.Box(given.dark, along - 0.04, up + 0.08 + rail * (height - 0.19) * 0.5, width + 0.08, 0.03, 0.03, here.depth);
        }
    }
}

void AddCooler(Part::GroundFloor given, BuildingWall here, float along, float up)
{
    here.Box(given.label, along, up, 0.72, 0.44, 0.42, here.depth - 0.02);
    here.Box(given.louvre, along + 0.05, up + 0.05, 0.46, 0.34, 0.015, here.depth + 0.4);
    here.Box(given.trim, along - 0.02, up - 0.04, 0.76, 0.04, 0.4, here.depth);
    here.Box(given.rubber, along + 0.56, up + 0.06, 0.1, 0.3, 0.015, here.depth + 0.4);
}

void AddBells(Part::GroundFloor given, BuildingWall here, float along, float up, int seed)
{
    here.Box(given.steel, along, up, 0.3, 0.52, 0.035, here.depth);
    here.Box(given.dark, along + 0.04, up + 0.4, 0.22, 0.08, 0.008, here.depth + 0.035);
    for (int row = 0; row < 5; ++row)
    {
        for (int column = 0; column < 2; ++column)
        {
            here.Box(given.label, along + 0.035 + column * 0.125, up + 0.045 + row * 0.066, 0.066, 0.026, 0.006, here.depth + 0.035);
            here.Box(here.Chance(seed + row * 2 + column) < 0.18 ? given.light : given.dark, along + 0.108 + column * 0.125, up + 0.046 + row * 0.066, 0.024, 0.024, 0.014, here.depth + 0.035);
        }
    }
}

void AddMailBoxes(Part::GroundFloor given, BuildingWall here, float along, bool faces_left, int rows)
{
    here.Box(given.trim, faces_left ? along - 0.1 : along, 0.78, 0.1, rows * 0.2 + 0.06, here.depth - 0.5, 0.3);
    int columns = Math::Maximum(1, int((here.depth - 0.54) / 0.27));
    for (int row = 0; row < rows; ++row)
    {
        for (int column = 0; column < columns; ++column)
        {
            here.Box(given.steel, faces_left ? along - 0.115 : along + 0.1, 0.82 + row * 0.2, 0.015, 0.17, 0.24, 0.33 + column * 0.27);
            here.Box(given.dark, faces_left ? along - 0.12 : along + 0.11, 0.94 + row * 0.2, 0.01, 0.02, 0.15, 0.375 + column * 0.27);
        }
    }
}

void AddLeaf(Part::GroundFloor given, BuildingWall here, Content::Finish paint, Content::Finish glass, float along, float width, float height, float ahead, bool is_left)
{
    here.Box(paint, along, 0.02, width, height - 0.02, 0.05, ahead);
    here.Box(given.steel, along + 0.02, 0.04, width - 0.04, 0.24, 0.008, ahead + 0.05);
    if (glass.exists)
    {
        here.Box(given.trim, along + width * 0.5 - 0.2, 1.05, 0.4, 0.82, 0.018, ahead + 0.05);
        here.Picture(glass, along + width * 0.5 - 0.16, 1.09, 0.32, 0.74, ahead + 0.072);
    }
    else
    {
        here.Box(paint, along + 0.14, 0.42, width - 0.28, 0.58, 0.014, ahead + 0.05);
        here.Box(paint, along + 0.14, 1.16, width - 0.28, 0.72, 0.014, ahead + 0.05);
    }
    here.Box(given.steel, is_left ? along + width - 0.1 : along + 0.04, 0.9, 0.06, 0.24, 0.012, ahead + 0.05);
    here.Box(given.steel, is_left ? along + width - 0.17 : along + 0.05, 1.01, 0.12, 0.025, 0.05, ahead + 0.062);
}

void AddFrame(Part::GroundFloor given, BuildingWall here, float along, float width, float height, float ahead)
{
    here.Box(given.trim, along - 0.08, 0, 0.08, height + 0.08, 0.12, ahead);
    here.Box(given.trim, along + width, 0, 0.08, height + 0.08, 0.12, ahead);
    here.Box(given.trim, along, height, width, 0.08, 0.12, ahead);
}

void AddLobby(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float wide = Math::Minimum(width - 1.1, 2.5 + here.Chance(seed) * 0.9);
    float left = from + 0.35 + (width - wide - 0.85) * here.Chance(seed + 1);
    float high = Math::Minimum(2.85, here.height - 0.35);
    bool  is_left = here.Chance(seed + 2) < 0.5;
    float door = 1.05;
    float gate = is_left ? left + 0.14 : left + wide - 0.14 - door;
    float side = is_left ? gate + door + 0.16 : left + 0.16;
    AddRecess(given, here, from, width, left, wide, high);
    here.Box(given.floor, left, 0, wide, 0.03, here.depth);
    here.Box(given.rubber, gate - 0.05, 0.03, door + 0.1, 0.015, 0.75, 0.25);
    here.Box(FootOf(given, here), left, 0, wide, 1.0, 0.04);
    here.Box(given.trim, left, 1.0, wide, 0.04, 0.05);
    here.Box(given.concrete, left, 1.04, wide, high - 1.04, 0.03);
    AddFrame(given, here, gate, door, 2.14, 0.03);
    here.Box(given.trim, gate - 0.08, high - 0.06, door + 0.16, 0.06, 0.12, 0.03);
    here.Picture(given.hall, gate, 2.22, door, high - 2.28, 0.1);
    AddLeaf(given, here, DoorOf(given, here, seed + 3), given.hall, gate, door, 2.14, 0.05, is_left);
    float pane = wide - door - 0.62;
    if (pane > 0.5)
    {
        here.Picture(given.hall, side, 0.32, pane, high - 0.42, 0.09);
        here.Box(given.trim, side - 0.05, 0.26, pane + 0.1, 0.07, 0.13, 0.03);
        here.Box(given.trim, side - 0.05, high - 0.12, pane + 0.1, 0.07, 0.13, 0.03);
        here.Box(given.trim, side - 0.05, 0.26, 0.06, high - 0.32, 0.13, 0.03);
        here.Box(given.trim, side + pane - 0.01, 0.26, 0.06, high - 0.32, 0.13, 0.03);
        here.Box(given.trim, side, 1.1, pane, 0.05, 0.11, 0.03);
    }
    AddMailBoxes(given, here, is_left ? left + wide : left, is_left, 4);
    AddBells(given, here, is_left ? left - 0.33 : left + wide + 0.05, 1.2, seed + 10);
    here.Box(given.light, left + wide * 0.5 - 0.45, high - 0.05, 0.9, 0.05, 0.16, here.depth * 0.5);
    here.Place(given.lamp, left + wide * 0.5, high - 0.28, here.depth * 0.62);
    here.Box(given.dark, left - 0.16, high, wide + 0.32, 0.3, 0.46, here.depth - 0.04);
    here.Box(given.trim, left - 0.18, high + 0.27, wide + 0.36, 0.06, 0.49, here.depth - 0.04);
    here.Write(given.numbers, "" + (int(here.Chance(5) * 88 + 11) * 100 + seed / 100 % 20 * 4 + 12), left + wide * 0.5 - 0.32, high + 0.05, 0.18, here.depth + 0.42, 0.02, "cyberfall:sign_plain");
}

void AddFlats(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    int   count  = Math::Maximum(1, int(width / 2.3));
    float step   = width / count;
    float low    = 1.05;
    float high   = Math::Minimum(here.height - 0.5, 2.55);
    bool  barred = here.Chance(seed + 1) < 0.55;
    for (int window = 0; window < count; ++window)
    {
        float wide = Math::Minimum(step - 0.75, 1.1 + here.Chance(seed + 2) * 0.35);
        float left = from + (window + 0.5) * step - wide * 0.5;
        AddWallAround(given, here, from + window * step, step, left, wide, low, high);
        AddWindow(given, here, given.shut, left, low, wide, high - low, seed + 3, barred);
        if (here.Chance(seed + 10 + window) < 0.34)
        {
            AddCooler(given, here, left + (wide - 0.72) * 0.5, high + 0.24);
        }
        else if (!barred && here.Chance(seed + 20 + window) < 0.6)
        {
            here.Box(given.trim, left, low - 0.06, wide, 0.24, 0.24, here.depth + 0.1);
            for (int plant = 0; plant < 3; ++plant)
            {
                here.Place(given.green_3, left + (plant + 0.5) * wide / 3, low + 0.12, here.depth + 0.22, here.Chance(seed + 30 + window * 3 + plant) * 360, 0.6);
            }
        }
    }
    if (count > 1)
    {
        AddConduit(given, here, from + step, 0.3, here.height, here.depth + 0.05);
        if (here.Chance(seed + 40) < 0.6)
        {
            AddLamp(given, here, from + step, 2.35, here.depth + 0.07);
        }
    }
}

void AddStairs(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float wide = 1.45;
    float left = from + 0.5 + (width - wide - 1.5) * here.Chance(seed);
    float high = Math::Minimum(2.6, here.height - 0.4);
    AddRecess(given, here, from, width, left, wide, high);
    here.Box(given.concrete, left, 0, wide, high, 0.03);
    int steps = int((here.depth - 0.4) / 0.24);
    for (int step = 0; step < steps; ++step)
    {
        here.Box(given.concrete, left, 0, wide, 0.18 * (step + 1), here.depth - 0.4 - step * 0.24);
        here.Box(given.hazard, left, 0.18 * (step + 1), wide, 0.006, 0.05, here.depth - 0.45 - step * 0.24);
    }
    here.Box(given.light, left + wide * 0.5 - 0.3, high - 0.06, 0.6, 0.06, 0.14, 0.5);
    here.Place(given.lamp, left + wide * 0.5, high - 0.35, here.depth * 0.6);
    for (int bar = 0; bar <= 10; ++bar)
    {
        here.Box(given.dark, left + 0.03 + bar * (wide - 0.085) / 10, 0.05, 0.025, high - 0.1, 0.025, here.depth - 0.14);
    }
    for (int rail = 0; rail < 4; ++rail)
    {
        here.Box(given.dark, left, 0.05 + rail * (high - 0.15) / 3, wide, 0.05, 0.05, here.depth - 0.155);
    }
    here.Box(given.steel, left + wide - 0.24, 0.95, 0.16, 0.24, 0.07, here.depth - 0.16);
    here.Box(given.trim, left - 0.09, 0, 0.09, high + 0.09, 0.05, here.depth);
    here.Box(given.trim, left + wide, 0, 0.09, high + 0.09, 0.05, here.depth);
    here.Box(given.trim, left - 0.09, high, wide + 0.18, 0.09, 0.05, here.depth);
    bool  is_right = left + wide + 0.9 < from + width;
    float beside   = is_right ? left + wide + 0.24 : left - 0.64;
    AddBells(given, here, beside, 1.2, seed + 10);
    AddConduit(given, here, beside + 0.15, 1.72, here.height, here.depth);
    float rest = is_right ? left + wide + 0.9 : from;
    if (is_right && from + width - rest > 1.1)
    {
        here.Picture(given.grille, rest + 0.1, 1.5, 0.8, 0.8, here.depth + 0.03);
        here.Box(given.trim, rest + 0.06, 1.46, 0.88, 0.88, 0.025, here.depth);
    }
}

void AddGate(Part::GroundFloor given, BuildingWall here, float left, float wide, float low, float high, float ahead)
{
    here.Box(GateOf(given, here), left, low, wide, high - low, 0.05, ahead);
    here.Box(given.rubber, left, low, wide, 0.07, 0.08, ahead);
    here.Box(given.trim, left, low + 0.07, wide, 0.1, 0.075, ahead);
    here.Box(given.steel, left, low, 0.09, high - low, 0.12, ahead);
    here.Box(given.steel, left + wide - 0.09, low, 0.09, high - low, 0.12, ahead);
    here.Box(given.dark, left, high - 0.34, wide, 0.34, 0.32, ahead);
    here.Box(given.steel, left + wide * 0.5 - 0.09, low + 0.2, 0.18, 0.05, 0.05, ahead + 0.05);
}

void AddGarage(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float wide = Math::Minimum(width - 0.9, 3.1);
    float left = from + 0.45 + (width - wide - 0.9) * here.Chance(seed);
    float high = Math::Minimum(2.8, here.height - 0.4);
    AddRecess(given, here, from, width, left, wide, high);
    here.Box(given.concrete, left, 0, wide, 0.03, here.depth);
    AddGate(given, here, left, wide, 0.03, high, here.depth - 0.75);
    for (int side = 0; side < 2; ++side)
    {
        float at = side == 0 ? left - 0.16 : left + wide;
        here.Box(given.hazard, at, 0, 0.16, 1.1, 0.1, here.depth);
        here.Box(given.steel, at, 1.1, 0.16, high - 1.1, 0.03, here.depth);
    }
    here.Box(given.steel, left - 0.16, high, wide + 0.32, 0.16, 0.03, here.depth);
    AddLamp(given, here, left + wide * 0.5, high + 0.28, here.depth);
    if (from + width - left - wide > 0.9)
    {
        here.Box(given.trim, left + wide + 0.3, 1.15, 0.2, 0.3, 0.09, here.depth);
        here.Box(given.light, left + wide + 0.36, 1.34, 0.08, 0.04, 0.01, here.depth + 0.09);
        AddConduit(given, here, left + wide + 0.4, 1.45, here.height, here.depth);
    }
}

void AddDock(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float stair = 1.15;
    float wide  = Math::Minimum(width - stair - 0.9, 3.6);
    bool  is_left = here.Chance(seed) < 0.5;
    float whole = wide + stair;
    float left  = from + (width - whole) * 0.5;
    float deck  = is_left ? left + stair : left;
    float climb = is_left ? left : left + wide;
    float high  = Math::Minimum(3.35, here.height - 0.35);
    AddRecess(given, here, from, width, left, whole, high);
    here.Box(given.concrete, deck, 0, wide, 0.9, here.depth - 0.05);
    here.Box(given.hazard, deck, 0.8, wide, 0.1, 0.02, here.depth - 0.05);
    here.Box(given.concrete, climb, 0, stair, 0.9, 0.5);
    here.Box(given.concrete, left, 0.9, whole, high - 0.9, 0.03);
    for (int step = 0; step < 4; ++step)
    {
        here.Box(given.concrete, climb, 0, stair, 0.18 * (step + 1), 0.24, here.depth - 0.25 - step * 0.24);
    }
    AddGate(given, here, deck + 0.2, wide - 0.4, 0.9, high - 0.05, 0.05);
    for (int bumper = 0; bumper < 3; ++bumper)
    {
        here.Box(given.rubber, deck + 0.35 + bumper * (wide - 1.0) * 0.5, 0.3, 0.3, 0.45, 0.12, here.depth - 0.05);
    }
    float rail = is_left ? deck - 0.03 : climb;
    for (int post = 0; post < 2; ++post)
    {
        here.Box(given.hazard, rail, 0.9, 0.05, 0.95, 0.05, here.depth - 0.15 - post * 0.95);
    }
    here.Box(given.hazard, rail, 1.82, 0.05, 0.05, 1.0, here.depth - 1.1);
    here.Box(given.hazard, rail, 1.38, 0.05, 0.04, 1.0, here.depth - 1.1);
    here.Box(given.light, deck + wide * 0.5 - 0.6, high - 0.05, 1.2, 0.05, 0.14, here.depth - 0.5);
    here.Place(given.lamp, deck + wide * 0.5, high - 0.3, here.depth - 0.3);
}

void AddWorkshop(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    bool  is_left = here.Chance(seed) < 0.5;
    float door = 1.05;
    float high = Math::Minimum(3.0, here.height - 0.45);
    float half = door + 0.7;
    float gate = is_left ? from + 0.35 : from + width - 0.35 - door;
    float left = is_left ? from + half + 0.1 : from + 0.35;
    float wide = width - half - 0.45;
    AddWallAround(given, here, is_left ? from : from + width - half, half, gate, door, 0, 2.16);
    AddFrame(given, here, gate, door, 2.08, here.depth - 0.3);
    AddLeaf(given, here, DoorOf(given, here, seed + 1), here.Chance(seed + 2) < 0.5 ? given.wired : Content::Finish(), gate, door, 2.08, here.depth - 0.28, is_left);
    here.Box(given.concrete, gate - 0.1, 0, door + 0.2, 0.06, 0.45, here.depth - 0.25);
    AddLamp(given, here, gate + door * 0.5, 2.42, here.depth);
    AddWallAround(given, here, is_left ? from + half : from, width - half, left, wide, 1.0, high);
    float face    = here.depth - 0.16;
    int   columns = Math::Maximum(2, int(Math::Round(wide / 0.62)));
    int   rows    = Math::Maximum(2, int(Math::Round((high - 1.0) / 0.5)));
    here.Picture(given.wired, left, 1.0, wide, high - 1.0, face);
    for (int column = 0; column <= columns; ++column)
    {
        float thick = column % 2 == 0 ? 0.06 : 0.035;
        here.Box(given.dark, left + Math::Minimum(Math::Maximum(column * wide / columns - thick * 0.5, 0), wide - thick), 1.0, thick, high - 1.0, thick, face);
    }
    for (int row = 0; row <= rows; ++row)
    {
        here.Box(given.dark, left, 1.0 + Math::Minimum(Math::Maximum(row * (high - 1.0) / rows - 0.02, 0), high - 1.04), wide, 0.04, 0.045, face);
    }
    here.Box(given.concrete, left - 0.06, 0.92, wide + 0.12, 0.08, 0.26, here.depth - 0.16);
    here.Box(given.steel, left - 0.06, high, wide + 0.12, 0.14, 0.05, here.depth);
    if (here.Chance(seed + 3) < 0.6)
    {
        float duct = is_left ? left + wide - 0.62 : left + 0.2;
        here.Box(given.steel, duct, high - 0.45, 0.42, here.height - high + 0.45, 0.4, here.depth);
        here.Box(given.trim, duct - 0.03, high - 0.02, 0.48, 0.05, 0.44, here.depth);
        here.Box(given.dark, duct + 0.05, high - 0.4, 0.32, 0.3, 0.02, here.depth + 0.4);
    }
}

void AddUtility(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float wide = 1.7;
    bool  is_left = here.Chance(seed) < 0.5;
    float left = is_left ? from + 0.35 : from + width - 0.35 - wide;
    AddWallAround(given, here, from, width, left, wide, 0, 2.3);
    AddFrame(given, here, left, wide, 2.22, here.depth - 0.22);
    for (int leaf = 0; leaf < 2; ++leaf)
    {
        float at = left + leaf * wide * 0.5;
        here.Box(given.trim, at + 0.01, 0.03, wide * 0.5 - 0.02, 2.18, 0.05, here.depth - 0.24);
        here.Box(given.louvre, at + 0.09, 1.2, wide * 0.5 - 0.18, 0.9, 0.012, here.depth - 0.19);
        here.Box(given.louvre, at + 0.09, 0.14, wide * 0.5 - 0.18, 0.9, 0.012, here.depth - 0.19);
        here.Box(given.steel, leaf == 0 ? at + wide * 0.5 - 0.07 : at + 0.03, 1.06, 0.04, 0.1, 0.05, here.depth - 0.19);
    }
    AddLamp(given, here, left + wide * 0.5, 2.5, here.depth);
    float beside = is_left ? left + wide + 0.35 : from + 0.3;
    float room   = width - wide - 1.0;
    int   meters = Math::Minimum(5, int(room / 0.34));
    if (meters > 1)
    {
        here.Box(given.trim, beside, 1.02, meters * 0.34, 0.62, 0.03, here.depth);
        for (int meter = 0; meter < meters; ++meter)
        {
            float at = beside + 0.05 + meter * 0.34;
            here.Box(given.label, at, 1.12, 0.24, 0.36, 0.13, here.depth + 0.03);
            here.Box(given.dark, at + 0.04, 1.3, 0.16, 0.12, 0.012, here.depth + 0.16);
            here.Box(given.light, at + 0.045, 1.2, 0.02, 0.02, 0.01, here.depth + 0.16);
            AddConduit(given, here, at + 0.12, 1.48, 2.6 + meter % 2 * 0.1, here.depth + 0.03);
        }
        here.Box(given.steel, beside, 2.56, meters * 0.34 + 0.1, 0.16, 0.14, here.depth);
        AddConduit(given, here, beside + meters * 0.17, 2.7, here.height, here.depth + 0.03);
    }
    if (here.Chance(seed + 4) < 0.5 && room > 1.2)
    {
        here.Box(given.dark, beside + 0.1, 0.06, 0.95, 0.82, 0.34, here.depth + 0.05);
        here.Box(given.hazard, beside + 0.16, 0.66, 0.83, 0.12, 0.008, here.depth + 0.39);
    }
}

void AddMural(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float high    = Math::Minimum(here.height - 1.0, 3.0);
    float middle  = from + width * 0.5;
    float chance  = here.Chance(74 + seed / 100 % 3);
    AddWall(given, here, from, width, 0, here.height);
    here.Picture(chance < 0.2 ? given.mural_1 : chance < 0.4 ? given.mural_2 : chance < 0.6 ? given.mural_3 : chance < 0.8 ? given.mural_4 : given.mural_5, middle - high * 0.5, 0.8, high, high, here.depth + 0.012);
    here.Box(given.trim, middle - high * 0.5 - 0.06, 0.78, 0.06, high + 0.06, 0.03, here.depth);
    here.Box(given.trim, middle + high * 0.5, 0.78, 0.06, high + 0.06, 0.03, here.depth);
    here.Box(given.trim, middle - high * 0.5 - 0.06, 0.8 + high, high + 0.12, 0.06, 0.03, here.depth);
    for (int lamp = 0; lamp < 2; ++lamp)
    {
        float at = middle + (lamp - 0.5) * high * 0.6;
        here.Box(given.trim, at - 0.03, 0.9 + high, 0.06, 0.05, 0.6, here.depth);
        here.Box(given.trim, at - 0.15, 0.86 + high, 0.3, 0.08, 0.16, here.depth + 0.48);
        here.Box(given.light, at - 0.12, 0.84 + high, 0.24, 0.03, 0.12, here.depth + 0.5);
    }
    here.Place(given.lamp, middle, 0.72 + high, here.depth + 0.6);
    here.Place(given.bench, middle + (here.Chance(seed + 1) - 0.5) * 0.6, 0, here.depth + 0.36);
    for (int side = 0; side < 2; ++side)
    {
        float at = side == 0 ? from + 0.25 : from + width - 1.15;
        here.Box(FootOf(given, here), at, 0, 0.9, 0.5, 0.6, here.depth + 0.05);
        here.Box(given.concrete, at - 0.03, 0.5, 0.96, 0.05, 0.66, here.depth + 0.02);
        here.Place(GreenOf(given, here, seed + 2 + side), at + 0.45, 0.5, here.depth + 0.35, here.Chance(seed + 4 + side) * 360, 1);
    }
}

void AddMachines(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    float wide = Math::Minimum(width - 0.8, 3.3);
    float left = from + (width - wide) * 0.5;
    float high = Math::Minimum(2.6, here.height - 0.4);
    AddRecess(given, here, from, width, left, wide, high);
    here.Box(given.floor, left, 0, wide, 0.03, here.depth);
    here.Box(FootOf(given, here), left, 0, wide, high, 0.04);
    here.Box(given.light, left + 0.3, high - 0.05, wide - 0.6, 0.05, 0.12, here.depth - 0.5);
    here.Place(given.lamp, left + wide * 0.5, high - 0.3, here.depth - 0.35);
    bool swapped = here.Chance(seed) < 0.5;
    here.Place(swapped ? given.snacks : given.drinks, left + 0.62, 0.03, 0.5);
    here.Place(swapped ? given.drinks : given.snacks, left + 1.72, 0.03, 0.5);
    if (wide > 3)
    {
        here.Place(here.Chance(seed + 1) < 0.5 ? given.phone : given.bin, left + wide - 0.55, 0.03, 0.42);
    }
    here.Box(given.dark, left - 0.1, high, wide + 0.2, 0.12, 0.5, here.depth - 0.03);
    here.Box(given.trim, left - 0.12, high + 0.1, wide + 0.24, 0.05, 0.54, here.depth - 0.03);
}

void AddPlain(Part::GroundFloor given, BuildingWall here, float from, float width, int seed)
{
    AddWall(given, here, from, width, 0, here.height);
    float middle = from + width * (0.3 + here.Chance(seed) * 0.4);
    if (width > 1.6 && here.Chance(seed + 1) < 0.5)
    {
        here.Box(given.trim, middle - 0.5, 1.35, 1, 1, 0.03, here.depth);
        here.Picture(given.grille, middle - 0.46, 1.39, 0.92, 0.92, here.depth + 0.035);
    }
    else if (width > 1.6)
    {
        here.Box(given.label, middle - 0.35, 1, 0.7, 0.9, 0.2, here.depth);
        here.Box(given.trim, middle - 0.32, 1.03, 0.64, 0.84, 0.015, here.depth + 0.2);
        AddConduit(given, here, middle - 0.15, 1.9, here.height, here.depth);
        AddConduit(given, here, middle + 0.15, 0.1, 1, here.depth + 0.05);
    }
    here.Box(given.steel, from + 0.2, 0.15, 0.11, here.height - 0.15, 0.11, here.depth + 0.07);
}

bool IsRecess(int kind)
{
    return kind == 0 || kind == 2 || kind == 3 || kind == 4 || kind == 8;
}

float ShareOf(Part::GroundFloor given, int kind, float width, float height)
{
    switch (kind)
    {
        case 0:  return width >= 2.75 ? given.lobby    : 0;
        case 1:  return width >= 2   ? given.flats    : 0;
        case 2:  return width >= 3.2 ? given.stairs   : 0;
        case 3:  return width >= 3.8 ? given.garage   : 0;
        case 4:  return width >= 5   && height > 3.3 ? given.dock : 0;
        case 5:  return width >= 4.4 ? given.workshop : 0;
        case 6:  return width >= 3   ? given.utility  : 0;
        case 7:  return width >= 4.6 && height > 3 ? given.mural : 0;
        case 8:  return width >= 3   ? given.machines : 0;
    }
    return given.plain + 0.001;
}

int KindFor(Part::GroundFloor given, BuildingWall here, int seed, float width, float inner, int last, int before)
{
    float whole = 0;
    for (int kind = 0; kind < 10; ++kind)
    {
        whole += kind == last || kind == before ? 0 : ShareOf(given, kind, IsRecess(kind) ? inner : width, here.height);
    }
    float chosen = here.Chance(seed) * whole;
    for (int kind = 0; kind < 10; ++kind)
    {
        chosen -= kind == last || kind == before ? 0 : ShareOf(given, kind, IsRecess(kind) ? inner : width, here.height);
        if (chosen <= 0 && kind != last && kind != before)
        {
            return kind;
        }
    }
    return 9;
}

void AddBay(Part::GroundFloor given, BuildingWall here, int kind, float from, float width, int seed)
{
    switch (kind)
    {
        case 0:  AddLobby(given, here, from, width, seed);    break;
        case 1:  AddFlats(given, here, from, width, seed);    break;
        case 2:  AddStairs(given, here, from, width, seed);   break;
        case 3:  AddGarage(given, here, from, width, seed);   break;
        case 4:  AddDock(given, here, from, width, seed);     break;
        case 5:  AddWorkshop(given, here, from, width, seed); break;
        case 6:  AddUtility(given, here, from, width, seed);  break;
        case 7:  AddMural(given, here, from, width, seed);    break;
        case 8:  AddMachines(given, here, from, width, seed); break;
        default: AddPlain(given, here, from, width, seed);    break;
    }
}

float EdgeOf(Part::GroundFloor given, BuildingWall here, int bay, int count)
{
    return bay <= 0 ? 0 : bay >= count ? here.width : here.width * (bay + (here.Chance(900 + bay) - 0.5) * 0.3) / count;
}

void BuildGroundFloor(Part::GroundFloor given, BuildingWall here)
{
    int count  = Math::Maximum(1, int(Math::Round(here.width / Math::Maximum(given.bay, 3))));
    int lobby  = count > 2 ? 1 + int(here.Chance(901) * (count - 2)) : int(here.Chance(901) * count);
    int last   = -1;
    int before = -1;
    for (int bay = 0; bay < count; ++bay)
    {
        float from  = EdgeOf(given, here, bay, count);
        float width = EdgeOf(given, here, bay + 1, count) - from;
        float start = bay == 0 && here.corner_left > 0 ? here.corner_left + 0.35 : 0;
        float end   = bay == count - 1 && here.corner_right > 0 ? here.corner_right + 0.35 : 0;
        float inner = width - start - end;
        int   kind  = bay == lobby && given.lobby > 0 && inner >= 2.75 && last != 0 ? 0 : KindFor(given, here, 1000 + bay * 100, width, inner, last, bay + 1 == lobby ? 0 : before);
        if (IsRecess(kind))
        {
            AddWall(given, here, from, start, 0, here.height);
            AddWall(given, here, from + width - end, end, 0, here.height);
            AddBay(given, here, kind, from + start, inner, 2000 + bay * 100);
        }
        else
        {
            AddBay(given, here, kind, from, width, 2000 + bay * 100);
        }
        before = last;
        last   = kind;
    }
    here.Box(given.trim, 0, here.height - 0.14, here.width, 0.14, 0.12, here.depth);
}
