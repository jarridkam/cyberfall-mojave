void AddFaceWall(Part::ShopFace given, BuildingWall here, float from, float width, float up, float height)
{
    if (width > 0.02 && height > 0.02)
    {
        here.Box(given.walls.exists ? given.walls : here.walls, from, up, width, height, here.depth);
    }
}

void AddFaceLamp(Part::ShopFace given, BuildingWall here, float along, float up)
{
    here.Box(given.trim, along - 0.05, up, 0.08, 0.06, 0.3, here.depth + 0.14);
    here.Slope(given.trim, along - 0.2, up - 0.04, 0.4, 0.14, 0.26, 0.1, here.depth + 0.2);
    here.Box(given.light, along - 0.12, up - 0.06, 0.24, 0.03, 0.16, here.depth + 0.28);
    here.Place(given.lamp, along, up - 0.16, here.depth + 0.42);
}

void AddShopWindow(Part::ShopFace given, BuildingWall here, float from, float width)
{
    float low   = given.sill;
    float high  = given.top;
    int   panes = Math::Maximum(1, int(Math::Round(width / 1.5)));
    float pane  = width / panes;
    if (given.opens)
    {
        here.Window(given.glass, from, low, width, high - low, 0.04);
    }
    for (int bar = 0; !given.opens && bar < panes; ++bar)
    {
        here.Picture(given.glass, from + bar * pane, low, pane, high - low, 0.04);
    }
    here.Box(given.trim, from - 0.08, low - 0.08, width + 0.16, 0.08, here.depth + 0.06);
    here.Box(given.step, from - 0.14, low - 0.15, width + 0.28, 0.07, here.depth + 0.12);
    here.Box(given.trim, from - 0.08, high, width + 0.16, 0.1, here.depth);
    here.Box(given.trim, from - 0.08, low, 0.08, high - low, here.depth);
    here.Box(given.trim, from + width, low, 0.08, high - low, here.depth);
    for (int bar = 1; bar < panes; ++bar)
    {
        here.Box(given.trim, from + bar * pane - 0.03, low, 0.06, high - low, 0.1);
    }
    here.Box(given.trim, from, high - 0.44, width, 0.05, 0.1);
    if (given.barred)
    {
        int count = Math::Maximum(3, int(width / 0.15));
        for (int bar = 0; bar <= count; ++bar)
        {
            here.Box(given.trim, from + 0.01 + bar * (width - 0.04) / count, low, 0.022, high - low, 0.022, here.depth - 0.06);
        }
        for (int rail = 1; rail < 3; ++rail)
        {
            here.Box(given.trim, from, low + rail * (high - low) / 3, width, 0.03, 0.03, here.depth - 0.07);
        }
    }
    if (given.shutter.exists)
    {
        here.Box(given.trim, from - 0.04, high + 0.1, width + 0.08, 0.3, here.depth + 0.1);
        here.Box(given.shutter, from, high - 0.1, width, 0.16, 0.05, here.depth - 0.08);
    }
}

void AddFaceSide(Part::ShopFace given, BuildingWall here, float from, float to)
{
    float room = to - from;
    float wide = Math::Minimum(room - 1, given.widest);
    if (wide < 0.9)
    {
        AddFaceWall(given, here, from, room, 0, given.band);
        return;
    }
    float left = from + (room - wide) * 0.5;
    AddFaceWall(given, here, from, left - from, 0, given.band);
    AddFaceWall(given, here, left + wide, to - left - wide, 0, given.band);
    AddFaceWall(given, here, left, wide, 0, given.sill - 0.15);
    AddFaceWall(given, here, left, wide, given.top + 0.1, given.band - given.top - 0.1);
    AddShopWindow(given, here, left, wide);
}

void AddFoot(Part::ShopFace given, BuildingWall here, float from, float to)
{
    if (given.foot.exists && to - from > 0.05)
    {
        here.Box(given.foot, from, 0, to - from, 0.46, 0.04, here.depth);
        here.Box(given.trim, from, 0.46, to - from, 0.04, 0.06, here.depth);
    }
}

void AddBand(Part::ShopFace given, BuildingWall here)
{
    float tall = here.height - given.band;
    here.Box(given.board, 0, given.band, here.width, tall, here.depth + 0.12);
    here.Box(given.trim, 0, given.band - 0.06, here.width, 0.06, here.depth + 0.18);
    here.Box(given.trim, 0, here.height - 0.06, here.width, 0.06, 0.1, here.depth + 0.12);
    here.Box(given.line, 0.1, given.band + 0.03, here.width - 0.2, 0.035, 0.03, here.depth + 0.12);
    here.Box(given.line, 0.1, here.height - 0.12, here.width - 0.2, 0.035, 0.03, here.depth + 0.12);
    if (given.words.length > 0)
    {
        float size = Math::Minimum(given.size, (here.width - 1) / Math::Maximum(Text::Width(given.words, 1, given.font), 0.1));
        here.Write(given.letters, given.words, (here.width - Text::Width(given.words, size, given.font)) * 0.5, given.band + (tall - size) * 0.5, size, here.depth + 0.12, 0.07, given.font);
    }
}

void BuildShopFace(Part::ShopFace given, BuildingWall here)
{
    float middle = here.width * 0.5 + given.door;
    float left   = middle - given.door_width * 0.5;
    float right  = middle + given.door_width * 0.5;
    here.Box(given.floor, 0, 0, here.width, 0.03, here.depth);
    AddFaceWall(given, here, left - 0.1, given.door_width + 0.2, given.door_height + 0.1, given.band - given.door_height - 0.1);
    here.Box(given.trim, left - 0.1, 0, 0.1, given.door_height + 0.1, here.depth + 0.04);
    here.Box(given.trim, right, 0, 0.1, given.door_height + 0.1, here.depth + 0.04);
    here.Box(given.trim, left, given.door_height, given.door_width, 0.1, here.depth + 0.04);
    AddFaceSide(given, here, 0, left - 0.1);
    AddFaceSide(given, here, right + 0.1, here.width);
    AddFoot(given, here, 0, left - 0.1);
    AddFoot(given, here, right + 0.1, here.width);
    AddBand(given, here);
    if (given.awning.exists)
    {
        here.Slope(given.awning, 0.25, given.band - 0.34, here.width - 0.5, 0.22, 0.45, 0.05, here.depth + 0.02);
        for (float along = 0.3; along < here.width - 0.3; along += Math::Maximum((here.width - 0.66) / 3, 0.5))
        {
            here.Box(given.trim, along, given.band - 0.42, 0.05, 0.05, 0.44, here.depth);
        }
    }
    float away = Math::Minimum(Text::Width(given.words, given.size, given.font) * 0.5 + 0.35, here.width * 0.5 - 0.3);
    AddFaceLamp(given, here, here.width * 0.5 - away, here.height - 0.16);
    AddFaceLamp(given, here, here.width * 0.5 + away, here.height - 0.16);
    if (given.small.length > 0 && given.awning.exists)
    {
        float size = 0.15;
        here.Box(given.trim, 0.25, given.band - 0.44, here.width - 0.5, 0.24, 0.03, here.depth + 0.42);
        here.Write(given.line, given.small, middle - Text::Width(given.small, size, given.small_font) * 0.5, given.band - 0.395, size, here.depth + 0.45, 0.015, given.small_font);
    }
    else if (given.small.length > 0)
    {
        float size = 0.17;
        float wide = Text::Width(given.small, size, given.small_font);
        here.Box(given.trim, middle - wide * 0.5 - 0.12, given.door_height + 0.2, wide + 0.24, size + 0.16, here.depth + 0.07);
        here.Write(given.line, given.small, middle - wide * 0.5, given.door_height + 0.28, size, here.depth + 0.07, 0.02, given.small_font);
    }
}
