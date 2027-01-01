void AddWindows(Part::Plated given, BuildingWall here, float along, float width, float low, float high, int seed)
{
    int first = int((here.base + low) / given.storey) + 1;
    for (int level = first; level * given.storey - here.base + given.storey * 0.75f < high; ++level)
    {
        float up    = level * given.storey - here.base + 0.75f;
        float tall  = given.storey * 0.5f;
        int   panes = width / 2.2f < 1 ? 1 : int(width / 2.2f);
        float wide  = (width - 0.5f) / panes;
        for (int pane = 0; pane < panes; ++pane)
        {
            bool shines = here.Chance(seed * 131 + level * 17 + pane) < given.lit;
            here.Window(shines ? here.Chance(seed + level * 5 + pane * 3) < 0.7f ? given.lit_glass : given.dim_glass : given.glass, along + 0.25f + pane * wide + 0.08f, up, wide - 0.16f, tall, 0.04f);
        }
        here.Box(given.trim, along + 0.15f, up - 0.22f, width - 0.3f, 0.2f, 0.32f);
        here.Box(given.trim, along + 0.15f, up + tall, width - 0.3f, 0.14f, 0.18f);
    }
}

void AddLouvres(Part::Plated given, BuildingWall here, float along, float width, float low, float high)
{
    here.Panel(given.trim, along + 0.3f, low + 0.4f, width - 0.6f, high - low - 0.8f, 0.05f);
    int slats = int((high - low - 0.8f) / 0.9f);
    for (int slat = 0; slat < slats; ++slat)
    {
        here.Box(given.trim, along + 0.3f, low + 0.5f + slat * 0.9f, width - 0.6f, 0.22f, 0.45f);
    }
}

void AddRibs(Part::Plated given, BuildingWall here, float along, float width, float low, float high)
{
    int   ribs    = int(width / 1.1f) < 2 ? 2 : int(width / 1.1f);
    float spacing = width / ribs;
    for (int rib = 0; rib < ribs; ++rib)
    {
        here.Box(given.trim, along + (rib + 0.5f) * spacing - 0.17f, low + 0.2f, 0.34f, high - low - 0.4f, 0.55f);
    }
}

void AddPlate(Part::Plated given, BuildingWall here, float along, float width, float low, float high, int seed)
{
    here.Box(given.second, along + 0.15f, low + 0.15f, width - 0.3f, high - low - 0.3f, 0.3f);
    if (here.Chance(seed + 41) < 0.5f)
    {
        here.Box(given.trim, along + width * 0.5f - 0.12f, low + 0.15f, 0.24f, high - low - 0.3f, 0.42f);
    }
    if (here.Chance(seed + 43) < 0.35f)
    {
        float up = low + (high - low) * 0.62f;
        here.Box(given.trim, along + 0.6f, up, width - 1.2f, 1.5f, 0.7f);
        here.Panel(given.glass, along + 0.8f, up + 0.25f, width - 1.6f, 1.0f, 0.75f);
    }
}

void AddFoot(Part::Plated given, BuildingWall here, float along, float width, float low, int seed)
{
    float ground = -here.base;
    float pick   = here.Chance(seed);
    float middle = along + width * 0.5f;
    here.Box(given.second, along, 0, 0.45f, low, 0.62f);
    if (width < 3.2f)
    {
        return;
    }
    here.Box(given.line, along + 0.45f, low - 0.52f, width - 0.45f, 0.05f, 0.44f);
    here.Box(given.second, along + 0.45f, 0, width - 0.45f, ground + 0.5f, 0.5f);
    if (pick < 0.3f)
    {
        here.Box(given.trim, middle - 0.95f, ground, 1.9f, 2.62f, 0.56f);
        here.Panel(given.second, middle - 0.72f, ground + 0.04f, 1.44f, 2.3f, 0.58f);
        here.Box(given.trim, middle - 0.02f, ground + 0.04f, 0.04f, 2.3f, 0.6f);
        here.Panel(given.glass, middle - 0.5f, ground + 1.45f, 0.3f, 0.5f, 0.6f);
        here.Panel(given.glass, middle + 0.2f, ground + 1.45f, 0.3f, 0.5f, 0.6f);
        here.Box(given.line, middle - 0.1f, ground + 1.0f, 0.03f, 0.34f, 0.07f, 0.58f);
        here.Box(given.line, middle + 0.07f, ground + 1.0f, 0.03f, 0.34f, 0.07f, 0.58f);
        here.Box(given.trim, middle - 1.15f, ground + 2.62f, 2.3f, 0.14f, 1.2f);
        here.Box(given.lit_glass, middle - 0.7f, ground + 2.59f, 1.4f, 0.03f, 0.2f, 0.75f);
    }
    else if (pick < 0.68f)
    {
        int   panes = width < 3.6f ? 1 : int((width - 1.2f) / 1.8f);
        float step  = (width - 1.25f) / panes;
        for (int pane = 0; pane < panes; ++pane)
        {
            here.Window(here.Chance(seed + pane + 3) < given.lit ? given.lit_glass : given.glass, along + 0.85f + pane * step + 0.05f, ground + 0.95f, step - 0.1f, 1.9f, 0.43f);
            here.Box(given.trim, along + 0.85f + pane * step - 0.05f, ground + 0.85f, 0.1f, 2.1f, 0.54f);
        }
        here.Box(given.trim, along + 0.8f, ground + 0.8f, width - 1.15f, 0.12f, 0.58f);
        here.Box(given.trim, along + 0.8f, ground + 2.87f, width - 1.15f, 0.12f, 0.58f);
    }
    else
    {
        here.Box(given.trim, along + 0.9f, ground + 0.8f, width - 1.35f, 2.3f, 0.5f);
        for (float up = ground + 0.95f; up < ground + 2.95f; up += 0.26f)
        {
            here.Box(given.second, along + 1.02f, up, width - 1.59f, 0.13f, 0.6f);
        }
    }
}

void BuildPlated(Part::Plated given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey = given.storey;
    int   columns = int(here.width / given.bay) < 1 ? 1 : int(here.width / given.bay);
    float width   = here.width / columns;
    float field   = given.storey * given.collar;
    float low     = 0;
    if (here.base < 0.5f && here.height > 9)
    {
        low = 4.2f;
        here.Box(given.trim, 0, 0, here.width, low, 0.4f);
        for (int column = 0; column < columns; ++column)
        {
            AddFoot(given, here, column * width, width, low, 40000 + column * 7);
        }
    }
    for (int number = int((here.base + low) / field); low < here.height - 0.5f; ++number)
    {
        float high = Math::Minimum((number + 1) * field - here.base, here.height);
        if (high - low < 1.5f)
        {
            low = high;
            continue;
        }
        for (int column = 0; column < columns; ++column)
        {
            bool  turns = here.Chance(9000 + number * 53 + column) < 0.22f;
            float pick  = here.Chance(turns ? 5000 + number * 71 + column : 100 + column);
            float along = column * width;
            int   seed  = 20000 + number * 97 + column * 13;
            if (pick < given.plates)
            {
                AddPlate(given, here, along, width, low, high, seed);
            }
            else if (pick < given.plates + given.works * 0.5f)
            {
                AddLouvres(given, here, along, width, low, high);
            }
            else if (pick < given.plates + given.works)
            {
                AddRibs(given, here, along, width, low, high);
            }
            else
            {
                AddWindows(given, here, along, width, low, high, seed);
            }
        }
        if (high < here.height - 0.6f)
        {
            here.Box(given.trim, 0, high - 0.45f, here.width, 0.9f, 0.7f);
            here.Box(given.line, 0, high - 0.6f, here.width, 0.07f, 0.72f);
        }
        low = high;
    }
    here.Box(given.trim, 0,                  0, 0.6f, here.height, 0.5f);
    here.Box(given.trim, here.width - 0.6f,  0, 0.6f, here.height, 0.5f);
    here.Box(given.trim, 0, here.height - 0.7f, here.width, 0.7f, 0.85f);
}
