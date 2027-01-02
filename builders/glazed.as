void AddGlassFoot(Part::Glazed given, BuildingWall here, int columns, float width, float low)
{
    float ground = -here.base;
    for (int column = 0; column <= columns; ++column)
    {
        here.Box(given.frame, column * width - 0.35f, 0, 0.7f, low, 0.55f);
        here.Box(given.second, column * width - 0.45f, 0, 0.9f, ground + 0.6f, 0.65f);
    }
    here.Box(given.frame, 0, ground + 2.95f, here.width, 0.14f, 0.2f);
    here.Box(given.second, 0, 0, here.width, ground + 0.22f, 0.24f);
    here.Box(given.frame, 0, low - 0.5f, here.width, 0.5f, 0.8f);
    here.Box(given.line, 0.5f, low - 0.56f, here.width - 1.0f, 0.05f, 0.7f);
    for (int column = 0; column < columns; ++column)
    {
        here.Picture(given.rooms, column * width + 0.35f, ground + 0.35f, width - 0.7f, low - ground - 1.0f, 0.03f);
        here.Box(given.frame, (column + 0.5f) * width - 0.05f, ground + 0.2f, 0.1f, low - ground - 0.6f, 0.16f);
    }
}

void AddSolidBay(Part::Glazed given, BuildingWall here, float along, float width, float low, float high)
{
    here.Box(given.second, along, low, width, high - low, 0.22f);
    for (float up = low + 0.8f; up < high - 1.2f; up += given.storey)
    {
        here.Box(given.frame, along + 0.5f, up, width - 1.0f, 0.12f, 0.34f);
        here.Box(given.frame, along + 0.5f, up + 0.4f, width - 1.0f, 0.12f, 0.34f);
        here.Box(given.frame, along + 0.5f, up + 0.8f, width - 1.0f, 0.12f, 0.34f);
    }
}

void BuildGlazed(Part::Glazed given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey = given.storey;
    int   columns = int(here.width / given.bay + 0.5f) < 1 ? 1 : int(here.width / given.bay + 0.5f);
    float width   = here.width / columns;
    float field   = given.storey * given.belts;
    float low     = 0;
    if (here.base < 0.5f && here.height > 6)
    {
        low = Math::Minimum(4.2f, here.height);
        AddGlassFoot(given, here, columns, width, low);
    }
    if (here.height - low > 1)
    {
        for (int column = 0; column < columns; ++column)
        {
            float along = column * width;
            if (columns > 3 && here.Chance(700 + column) < given.solid)
            {
                AddSolidBay(given, here, along, width, low, here.height);
                continue;
            }
            int   panes = given.pattern == 1 || int(width / 1.8f) < 1 ? 1 : int(width / 1.8f);
            float reach = given.pattern == 2 ? 0.55f : 0.2f;
            for (int level = int((here.base + low) / given.storey + 0.01f); level * given.storey - here.base < here.height - 0.2f; ++level)
            {
                float foot = Math::Maximum(level * given.storey - here.base, low);
                float tall = Math::Minimum((level + 1) * given.storey - here.base, here.height) - foot;
                float sill = given.pattern == 1 ? 0.8f : 0.35f;
                if (tall > 2.2f)
                {
                    here.Picture(given.rooms, along + 0.1f, foot + sill, width - 0.2f, tall - sill - 0.3f, 0.03f, true);
                }
                for (int pane = 1; pane < panes; ++pane)
                {
                    here.Box(given.frame, along + pane * width / panes - 0.045f, foot, 0.09f, tall, 0.1f);
                }
                if (column > 0)
                {
                    here.Box(given.pattern == 2 ? given.second : given.frame, along - 0.09f, foot, 0.18f, tall, reach);
                }
            }
        }
        for (int level = int((here.base + low) / given.storey) + 1; level * given.storey - here.base < here.height - 1.0f; ++level)
        {
            float up = level * given.storey - here.base;
            if (level % given.belts == 0)
            {
                here.Box(given.frame, 0, up - 0.35f, here.width, 0.95f, 0.6f);
                here.Box(given.line, 0, up - 0.5f, here.width, 0.06f, 0.5f);
            }
            else if (given.pattern == 1)
            {
                here.Box(given.second, 0, up - 0.15f, here.width, 0.8f, 0.3f);
                here.Box(given.frame, 0, up + 0.65f, here.width, 0.08f, 0.38f);
            }
            else
            {
                here.Box(given.frame, 0, up - 0.06f, here.width, 0.12f, 0.14f);
            }
        }
    }
    here.Box(given.frame, 0, 0, 0.4f, here.height, 0.35f);
    here.Box(given.frame, here.width - 0.4f, 0, 0.4f, here.height, 0.35f);
    here.Box(given.frame, 0, here.height - 0.6f, here.width, 0.6f, 0.6f);
}
