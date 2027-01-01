void AddLamp(Part::Barrio given, BuildingWall here, float along, float up, float ahead)
{
    here.Box(given.trim, along - 0.45f, up, 0.9f, 0.14f, 0.34f, ahead);
    here.Box(given.lamp_glass, along - 0.36f, up - 0.03f, 0.72f, 0.03f, 0.24f, ahead + 0.05f);
    here.Place(given.lamp, along, up - 0.12f, ahead + 0.24f);
}

void AddPane(Part::Barrio given, BuildingWall here, float along, float up, float width, float height, float ahead, int seed)
{
    float louvre = here.Chance(seed) < 0.5f ? width * 0.42f : 0;
    float left   = here.Chance(seed + 1) < 0.5f ? louvre : 0;
    float wide   = width - louvre;
    here.Box(given.trim, along - 0.12f, up - 0.12f, width + 0.24f, 0.12f, 0.16f, ahead);
    here.Box(given.trim, along - 0.12f, up + height, width + 0.24f, 0.12f, 0.2f, ahead);
    here.Box(given.trim, along - 0.12f, up, 0.12f, height, 0.14f, ahead);
    here.Box(given.trim, along + width, up, 0.12f, height, 0.14f, ahead);
    here.Picture(given.lit_glass, along + left, up, wide, height, ahead + 0.04f, ahead <= 0);
    here.Box(given.trim, along + left + wide * 0.5f - 0.03f, up, 0.06f, height, 0.09f, ahead);
    if (louvre > 0)
    {
        float from = left > 0 ? along : along + wide;
        here.Box(given.trim, from, up, louvre, height, 0.04f, ahead);
        for (float slat = 0.08f; slat < height - 0.08f; slat += 0.17f)
        {
            here.Slope(given.panel, from + 0.04f, up + slat, louvre - 0.08f, 0.12f, 0.13f, 0.05f, ahead);
        }
    }
}

void AddStep(Part::Barrio given, BuildingWall here, float from, float to, int level)
{
    from = Math::Maximum(from, 0);
    to   = Math::Minimum(to, here.width);
    if (to - from < 0.02f)
    {
        return;
    }
    float low = given.band_height * 0.33f + level * given.band_step;
    float line = given.band_step * 1.3f;
    here.Panel(given.band_low,  from, 0,                       to - from, low - here.base,               0.02f);
    here.Panel(given.band_line, from, low - here.base,        to - from, line,                          0.02f);
    here.Panel(given.band_high, from, low + line - here.base, to - from, given.band_height - low - line, 0.02f);
}

void AddBand(Part::Barrio given, BuildingWall here, int bays, float bay)
{
    float tread = 0.46f;
    for (int border = 0; border <= bays; ++border)
    {
        float middle = border * bay;
        AddStep(given, here, middle - tread * 2.5f, middle - tread * 1.5f, 1);
        AddStep(given, here, middle - tread * 1.5f, middle - tread * 0.5f, 2);
        AddStep(given, here, middle - tread * 0.5f, middle + tread * 0.5f, 3);
        AddStep(given, here, middle + tread * 0.5f, middle + tread * 1.5f, 2);
        AddStep(given, here, middle + tread * 1.5f, middle + tread * 2.5f, 1);
        AddStep(given, here, middle + tread * 2.5f, middle + bay - tread * 2.5f, 0);
    }
}

void AddShopFace(Part::Barrio given, BuildingWall here)
{
    float foot  = -here.base;
    float top   = given.band_height - 0.15f;
    int   panes = int(here.width / 1.9f) < 1 ? 1 : int(here.width / 1.9f);
    float step  = (here.width - 0.9f) / panes;
    for (int pane = 0; pane < panes; ++pane)
    {
        here.Box(given.trim, 0.45f + pane * step - 0.05f, foot + 0.75f, 0.1f, top - 0.75f, 0.16f);
    }
    here.Picture(given.shop_glass, 0.45f, foot + 0.75f, here.width - 0.9f, top - 0.75f, 0.04f, true);
    here.Box(given.trim, here.width - 0.5f, foot + 0.75f, 0.1f, top - 0.75f, 0.16f);
    here.Box(given.trim, 0.45f, foot + 0.65f, here.width - 0.9f, 0.1f, 0.18f);
    here.Box(given.trim, 0.45f, foot + 2.45f, here.width - 0.9f, 0.08f, 0.14f);
    here.Box(given.band_high, 0.45f, 0, here.width - 0.9f, foot + 0.65f, 0.12f);
    here.Box(given.band_high, 0,                  0, 0.45f, foot + top, 0.18f);
    here.Box(given.band_high, here.width - 0.45f, 0, 0.45f, foot + top, 0.18f);
    here.Slope(given.awning, 0, foot + top, here.width, 0.85f, 1.35f, 0.3f);
    here.Slope(given.band_line, 0, foot + top + 0.02f, here.width, 0.34f, 1.32f, 0.9f, 0.05f);
    for (float along = 1.2f; along < here.width - 0.6f; along += 2.6f)
    {
        here.Place(given.lamp, along, foot + top - 0.15f, 0.8f);
        here.Box(given.lamp_glass, along - 0.4f, foot + top - 0.03f, 0.8f, 0.03f, 0.18f, 0.7f);
    }
}

void AddPod(Part::Barrio given, BuildingWall here, float along, float low, float width, float height, float depth, int seed)
{
    float under = Math::Minimum(depth * 0.75f, 0.95f);
    float roof  = 0.65f;
    here.Slope(given.panel, along, low, width, under, 0.12f, depth);
    here.Box(given.panel, along, low + under, width, height - under - roof, depth);
    here.Slope(given.trim, along - 0.08f, low + height - roof, width + 0.16f, roof, depth + 0.14f, 0.2f);
    here.Box(given.trim, along - 0.05f, low + under - 0.05f, width + 0.1f, 0.12f, depth + 0.06f);
    float rows = Math::Maximum(1, Math::Round((height - under - roof) / given.storey));
    float each = (height - under - roof) / rows;
    for (int row = 0; row < rows; ++row)
    {
        float tall = Math::Minimum(each - 0.75f, 1.75f);
        AddPane(given, here, along + 0.4f, low + under + row * each + 0.42f, width - 0.8f, tall, depth, seed + row * 7);
        if (row > 0)
        {
            here.Box(given.trim, along, low + under + row * each - 0.06f, width, 0.12f, depth + 0.05f);
        }
    }
    here.Box(given.trim, along,                 low + under, 0.1f, height - under - roof, depth + 0.04f);
    here.Box(given.trim, along + width - 0.1f, low + under, 0.1f, height - under - roof, depth + 0.04f);
}

void AddBalcony(Part::Barrio given, BuildingWall here, float along, float up, float width, int seed)
{
    float depth = 1.35f;
    here.Slope(given.panel, along, up - 0.5f, width, 0.5f, 0.2f, depth);
    here.Box(given.trim,  along, up, width, 0.1f, depth);
    here.Box(given.panel, along, up + 0.1f, width, 0.85f, 0.12f, depth - 0.12f);
    here.Box(given.panel, along, up + 0.1f, 0.12f, 0.85f, depth - 0.12f);
    here.Box(given.panel, along + width - 0.12f, up + 0.1f, 0.12f, 0.85f, depth - 0.12f);
    here.Box(given.trim,  along - 0.03f, up + 0.95f, width + 0.06f, 0.07f, 0.2f, depth - 0.16f);
    AddPane(given, here, along + 0.5f, up + 0.22f, width - 1, 2.1f, 0, seed);
    here.Slope(given.trim, along, up + 2.6f, width, 0.3f, 1.0f, 0.3f);
}

void AddCooler(Part::Barrio given, BuildingWall here, float along, float up)
{
    here.Box(given.box, along, up, 1.25f, 0.95f, 0.75f);
    here.Box(given.trim, along - 0.06f, up - 0.1f, 1.37f, 0.1f, 0.65f);
    here.Box(given.trim, along + 0.12f, up + 0.14f, 0.6f, 0.66f, 0.02f, 0.75f);
    for (int slat = 0; slat < 5; ++slat)
    {
        here.Box(given.box, along + 0.15f, up + 0.2f + slat * 0.12f, 0.54f, 0.05f, 0.04f, 0.75f);
    }
    here.Box(given.band_low, along + 0.8f, up + 0.3f, 0.33f, 0.12f, 0.02f, 0.75f);
}

void AddDrain(Part::Barrio given, BuildingWall here, float along, float low, float high)
{
    if (high - low < 2)
    {
        return;
    }
    here.Box(given.pipe, along - 0.13f, low, 0.26f, high - low, 0.2f, 0.06f);
    here.Box(given.pipe, along - 0.09f, low, 0.18f, high - low, 0.28f, 0.02f);
    for (float up = low + 1.2f; up < high - 0.3f; up += 3.1f)
    {
        here.Box(given.pipe, along - 0.18f, up, 0.36f, 0.16f, 0.34f);
        here.Box(given.trim, along - 0.24f, up + 0.24f, 0.48f, 0.05f, 0.31f);
    }
}

void AddConduits(Part::Barrio given, BuildingWall here, float along, float low, float high, int count)
{
    for (int line = 0; line < count; ++line)
    {
        here.Box(given.trim, along + line * 0.13f, low, 0.07f, high - low - line * 0.13f, 0.09f, 0.03f);
    }
    for (float up = low + 0.6f; up < high - 0.4f; up += 1.6f)
    {
        here.Box(given.box, along - 0.05f, up, count * 0.13f + 0.04f, 0.05f, 0.14f);
    }
}

void AddMeters(Part::Barrio given, BuildingWall here, float along, float up, int seed)
{
    here.Box(given.panel, along, up, 0.62f, 0.95f, 0.24f);
    here.Box(given.trim, along + 0.05f, up + 0.06f, 0.52f, 0.83f, 0.02f, 0.24f);
    here.Box(given.box, along + 0.12f, up + 0.52f, 0.38f, 0.26f, 0.03f, 0.25f);
    AddConduits(given, here, along + 0.1f, up + 0.95f, up + 1.6f + here.Chance(seed) * 1.4f, 3);
}

void AddVent(Part::Barrio given, BuildingWall here, float along, float up, float width, float height)
{
    here.Box(given.trim, along - 0.07f, up - 0.07f, width + 0.14f, height + 0.14f, 0.1f);
    for (float slat = 0.02f; slat < height - 0.05f; slat += 0.15f)
    {
        here.Slope(given.panel, along, up + slat, width, 0.12f, 0.14f, 0.04f, 0.08f);
    }
}

void AddSeams(Part::Barrio given, BuildingWall here, float from, float to, float low, float high)
{
    for (float up = low + given.storey * 0.5f; up < high - 0.4f; up += given.storey)
    {
        here.Box(given.trim, from, up, to - from, 0.035f, 0.025f);
    }
}

void BuildBarrio(Part::Barrio given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey = given.storey;
    if (here.height < given.storey + 2)
    {
        AddVent(given, here, here.width * 0.2f, here.height * 0.3f, here.width * 0.6f, here.height * 0.4f);
        here.Slope(given.trim, 0, here.height - 0.4f, here.width, 0.4f, 0.3f, 0.1f);
        return;
    }
    bool  street = here.base < 0.5f;
    int   bays   = int(here.width / given.bay) < 1 ? 1 : int(here.width / given.bay);
    float bay    = here.width / bays;
    int   first  = street ? 1 : int(here.base / given.storey + 0.9f);
    if (street && given.shop)
    {
        AddShopFace(given, here);
    }
    if (street && !given.shop)
    {
        AddBand(given, here, bays, bay);
        for (int column = 0; column < bays; ++column)
        {
            float wide = Math::Minimum(bay - 1.9f, 2.7f);
            if (wide > 0.9f && here.Chance(column + 300) < 0.72f)
            {
                AddPane(given, here, (column + 0.5f) * bay - wide * 0.5f, given.band_height * 0.42f - here.base, wide, Math::Minimum(given.band_height * 0.52f, given.storey - 0.75f - given.band_height * 0.42f), 0, 400 + column * 11);
            }
        }
    }
    if (street)
    {
        here.Box(given.trim, 0, given.band_height - here.base, here.width, 0.32f, 0.22f);
    }
    int storeys = int((here.base + here.height - 0.7f) / given.storey);
    for (int column = 0; column < bays; ++column)
    {
        float from = column * bay;
        if (column > 0)
        {
            here.Box(given.trim, from - 0.15f, street ? given.band_height - here.base : 0, 0.3f, here.height - (street ? given.band_height - here.base : 0) - 0.4f, 0.18f);
        }
        int level = first;
        while (level < storeys)
        {
            float low  = level * given.storey - here.base;
            int   seed = 1000 + column * 97 + level * 13;
            float pick = here.Chance(seed);
            int   tall = here.Chance(seed + 1) < given.tall && level + 1 < storeys ? 2 : 1;
            if (pick < given.pods && bay > 3)
            {
                AddPod(given, here, from + 0.4f, low - 0.45f, bay - 0.8f, given.storey * tall + 0.3f, given.reach * (0.7f + 0.5f * here.Chance(seed + 2)), seed + 20);
                level += tall;
                continue;
            }
            if (pick < given.pods + given.balconies && bay > 3)
            {
                AddBalcony(given, here, from + 0.45f, low, bay - 0.9f, seed + 40);
            }
            else if (here.Chance(seed + 5) < given.blank)
            {
                AddVent(given, here, from + bay * 0.5f - 0.7f, low + 1.2f, 1.4f, 1.1f);
                AddConduits(given, here, from + bay * 0.5f + 1.1f, low, low + given.storey, 2 + int(here.Chance(seed + 6) * 3));
            }
            else
            {
                float wide = Math::Minimum(bay - 1.2f, 3.2f);
                AddPane(given, here, from + (bay - wide) * 0.5f, low + 0.95f, wide, 1.6f, 0, seed + 60);
                if (here.Chance(seed + 3) < given.coolers)
                {
                    AddCooler(given, here, from + bay * 0.5f - 0.6f, low - 0.25f);
                }
            }
            here.Box(given.trim, from, low - 0.08f, bay, 0.16f, 0.1f);
            ++level;
        }
    }
    float above = street ? given.band_height - here.base + 0.3f : 0;
    AddSeams(given, here, 0.35f, here.width - 0.35f, above, here.height - 0.8f);
    if (here.width > 6)
    {
        int drained = 1 + int(here.Chance(71) * (bays - 1));
        AddDrain(given, here, Math::Minimum(drained * bay, here.width - 0.6f) + 0.36f, street && !given.shop ? -here.base + 0.15f : above, here.height - 0.7f);
        if (street && !given.shop)
        {
            AddMeters(given, here, 0.6f, -here.base + 1.1f, 83);
        }
    }
    here.Box(given.trim, 0,                 street ? given.band_height - here.base : 0, 0.35f, here.height - (street ? given.band_height - here.base : 0), 0.24f);
    here.Box(given.trim, here.width - 0.35f, street ? given.band_height - here.base : 0, 0.35f, here.height - (street ? given.band_height - here.base : 0), 0.24f);
    here.Slope(given.trim, 0, here.height - 0.75f, here.width, 0.75f, 0.55f, 0.15f);
}
