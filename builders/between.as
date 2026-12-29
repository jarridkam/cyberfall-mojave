void upright(strand path, content::finish finish, float at, float side, float up, float width, float height, float thickness)
{
    path.beam(finish, path.level(at, side, up), path.level(at, side, up + height), width, thickness, path.level(at, 1) - path.level(at));
}

void round_bar(strand path, content::finish finish, vector3 from, vector3 to, float thickness)
{
    path.beam(finish, from, to, thickness, thickness);
}

float jitter(strand path, int number, float most)
{
    return (path.chance(number) * 2 - 1) * most;
}

float far_wall(strand path)
{
    return path.is_jutting ? path.length : path.length - 0.12f;
}

void add_struts(strand path, content::finish steel, float side, float drop, float thickness)
{
    float reach = math::minimum(path.length * 0.42f, drop * 1.1f);
    path.beam(steel, path.level(0.1f, side, -drop), path.level(0.1f + reach, side, -0.1f), thickness, thickness);
    path.box(steel, 0.05f, 0.22f, side, -drop - 0.25f, thickness * 2.2f, drop);
    if (!path.is_jutting)
    {
        path.beam(steel, path.level(path.length - 0.1f, side, -drop), path.level(path.length - 0.1f - reach, side, -0.1f), thickness, thickness);
        path.box(steel, path.length - 0.22f, path.length - 0.05f, side, -drop - 0.25f, thickness * 2.2f, drop);
    }
}

void build_hung_rooms(part::hung_rooms given, strand path)
{
    int   storeys = int(math::clamped(math::round(path.tall / given.storey), 1, 12));
    float storey  = path.tall / storeys;
    float half    = path.broad * 0.5f;

    path.box(given.walls, 0, path.length, 0, 0, path.broad, path.tall);
    path.box(given.trim, 0, path.length + (path.is_jutting ? 0.12f : 0.0f), 0, -0.16f, path.broad + 0.3f, 0.3f);
    path.box(given.trim, 0, path.length + (path.is_jutting ? 0.12f : 0.0f), 0, path.tall - 0.1f, path.broad + 0.34f, 0.32f);

    for (int level = 0; level < storeys; ++level)
    {
        if (level > 0)
        {
            path.box(given.trim, 0, path.length, 0, level * storey - 0.09f, path.broad + 0.2f, 0.18f);
        }
        for (int edge = -1; edge <= 1; edge += 2)
        {
            add_windows(given, path, level * storey, storey, edge * half, level * 64 + (edge + 1) * 512);
        }
        if (path.is_jutting)
        {
            path.box(given.steel, path.length, path.length + 0.07f, 0, level * storey + 0.85f, path.broad - 0.7f, 1.5f);
            path.box(path.chance(level + 4000) < given.lit ? given.lit_glass : given.dark_glass, path.length + 0.05f, path.length + 0.09f, 0, level * storey + 0.95f, path.broad - 0.9f, 1.3f);
            int panes = int(math::clamped(math::round((path.broad - 0.9f) / 0.95f), 1, 12));
            for (int pane = 1; pane < panes; ++pane)
            {
                path.box(given.steel, path.length + 0.05f, path.length + 0.13f, (path.broad - 0.9f) * (float(pane) / panes - 0.5f), level * storey + 0.95f, 0.06f, 1.3f);
            }
        }
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.steel, 0, path.length, edge * half * 0.62f, -0.5f, 0.2f, 0.36f);
        if (given.brace > 0)
        {
            add_struts(path, given.steel, edge * half * 0.62f, given.brace, 0.18f);
        }
    }
    int ribs = int(math::clamped(math::round(path.length / 1.5f), 1, 40));
    for (int rib = 0; rib <= ribs; ++rib)
    {
        path.box(given.steel, path.length * rib / ribs - 0.06f, path.length * rib / ribs + 0.06f, 0, -0.32f, path.broad + 0.1f, 0.18f);
    }
    int lamps = given.lamp_every <= 0 ? 0 : int(math::clamped(math::round(path.length / given.lamp_every), 1, 12));
    for (int lamp = 0; lamp < lamps; ++lamp)
    {
        path.place(given.lamp, path.level(path.length * (lamp + 0.5f) / lamps, 0, -0.34f), path.yaw(0));
    }
    add_roof_boxes(path, given.walls, given.dark_glass, given.steel, path.tall + 0.2f, 0.5f);
}

void add_windows(part::hung_rooms given, strand path, float floor, float storey, float side, int seed)
{
    float edge  = side < 0 ? -1.0f : 1.0f;
    float first = 0.35f;
    float last  = path.length - 0.35f;
    int   bays  = int(math::clamped(math::round((last - first) / given.bay), 1, 40));
    float bay   = (last - first) / bays;
    float sill  = floor + 0.85f;
    float high  = math::minimum(storey - 1.35f, 1.6f);

    path.box(given.steel, first, last, side + edge * 0.02f, sill - 0.1f, 0.24f, 0.1f);
    path.box(given.steel, first, last, side + edge * 0.02f, sill + high, 0.24f, 0.1f);
    for (int index = 0; index < bays; ++index)
    {
        float from = first + bay * index;
        float draw = path.chance(seed + index);
        path.box(given.steel, from - 0.05f, from + 0.05f, side + edge * 0.02f, sill, 0.2f, high);
        if (draw < given.shut)
        {
            path.box(given.shutter, from + 0.05f, from + bay - 0.05f, side, sill, 0.14f, high);
        }
        else
        {
            bool shines = draw < given.shut + given.lit * (1 - given.shut);
            path.box(shines ? given.lit_glass : given.dark_glass, from + 0.05f, from + bay - 0.05f, side, sill, 0.05f, high);
            path.box(given.steel, from + bay * 0.5f - 0.02f, from + bay * 0.5f + 0.02f, side + edge * 0.02f, sill, 0.08f, high);
        }
    }
    path.box(given.steel, last - 0.05f, last + 0.05f, side + edge * 0.02f, sill, 0.2f, high);
}

void add_roof_boxes(strand path, content::finish casing, content::finish grille, content::finish steel, float up, float share)
{
    int spots = int(path.length / 2.4f);
    for (int spot = 0; spot < spots; ++spot)
    {
        if (path.chance(7000 + spot) >= share)
        {
            continue;
        }
        float at   = path.length * (spot + 0.5f) / spots + jitter(path, 7100 + spot, 0.3f);
        float side = jitter(path, 7200 + spot, path.broad * 0.22f);
        float size = 0.8f + path.chance(7300 + spot) * 0.5f;
        float high = 0.7f + path.chance(7400 + spot) * 0.4f;
        path.box(steel, at - size * 0.4f, at + size * 0.4f, side, up, 0.5f, 0.14f);
        path.box(casing, at - size * 0.5f, at + size * 0.5f, side, up + 0.12f, 0.75f, high);
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.box(grille, at - size * 0.38f, at + size * 0.38f, side + edge * 0.37f, up + 0.24f, 0.04f, high - 0.24f);
            for (int slat = 0; slat < 5; ++slat)
            {
                path.box(casing, at - size * 0.4f, at + size * 0.4f, side + edge * 0.39f, up + 0.26f + slat * (high - 0.24f) / 5, 0.05f, 0.05f);
            }
        }
    }
}

void build_glass_walk(part::glass_walk given, strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(math::clamped(math::round(path.length / given.bay), 1, 40));
    float bay  = path.length / bays;

    path.box(given.floor, 0, path.length, 0, -0.26f, path.broad, 0.26f);
    path.box(given.floor, 0, path.length, 0, path.tall, path.broad + 0.1f, 0.16f);
    path.box(given.steel, 0, path.length, 0, -0.62f, 0.34f, 0.4f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.glass, 0, path.length, edge * half, 0.35f, 0.03f, path.tall - 0.35f);
        path.box(given.floor, 0, path.length, edge * half, 0, 0.08f, 0.35f);
        path.box(given.steel, 0, path.length, edge * (half - 0.05f), 1.05f, 0.05f, 0.05f);
        path.box(given.strip, 0.4f, path.length - 0.4f, edge * (half - 0.16f), path.tall - 0.06f, 0.07f, 0.05f);
        path.box(given.steel, 0.3f, 0.75f, edge * (half + 0.1f), -0.5f, 0.3f, path.tall + 0.9f);
        path.box(given.steel, path.length - 0.75f, path.length - 0.3f, edge * (half + 0.1f), -0.5f, 0.3f, path.tall + 0.9f);
        for (int index = 0; index <= bays; ++index)
        {
            path.box(given.steel, bay * index - 0.05f, bay * index + 0.05f, edge * half, -0.26f, 0.14f, path.tall + 0.26f);
        }
        add_struts(path, given.steel, edge * half * 0.55f, 1.2f, 0.12f);
    }
    path.box(given.steel, 0.3f, 0.75f, 0, path.tall, path.broad + 0.5f, 0.4f);
    path.box(given.steel, path.length - 0.75f, path.length - 0.3f, 0, path.tall, path.broad + 0.5f, 0.4f);
}

void build_machine_deck(part::machine_deck given, strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(math::clamped(math::round(path.length / given.girder), 2, 60));
    float bay  = path.length / bays;

    path.box(given.floor, 0, path.length, 0, -0.08f, path.broad, 0.08f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        float side = edge * (half - 0.07f);
        path.box(given.steel, 0, path.length, side, -0.22f, 0.14f, 0.18f);
        path.box(given.steel, 0, path.length, side, -0.1f - given.girder, 0.14f, 0.14f);
        path.box(given.steel, 0, path.length, side, 1.05f, 0.05f, 0.05f);
        path.box(given.steel, 0, path.length, side, 0.55f, 0.035f, 0.035f);
        for (int index = 0; index <= bays; ++index)
        {
            path.box(given.steel, bay * index - 0.035f, bay * index + 0.035f, side, -given.girder, 0.07f, given.girder + (index % 2 == 0 ? 1.08f : 0.0f));
            if (index < bays)
            {
                float begins = index % 2 == 0 ? -given.girder : -0.15f;
                float ends   = index % 2 == 0 ? -0.15f : -given.girder;
                path.beam(given.steel, path.level(bay * index, side, begins), path.level(bay * (index + 1), side, ends), 0.07f, 0.07f, path.level(0, 1) - path.level(0));
            }
        }
        path.box(given.steel, 0.05f, 0.25f, side, -given.girder - 0.5f, 0.3f, given.girder + 0.7f);
        if (!path.is_jutting)
        {
            path.box(given.steel, path.length - 0.25f, path.length - 0.05f, side, -given.girder - 0.5f, 0.3f, given.girder + 0.7f);
        }
    }
    float duct = half - 0.55f;
    path.box(given.duct, 0, path.length - (path.is_jutting ? 0.4f : 0.0f), duct, 0.35f, 0.75f, 0.75f);
    for (int index = 0; index <= int(path.length / 1.8f); ++index)
    {
        path.box(given.steel, index * 1.8f + 0.3f, index * 1.8f + 0.38f, duct, 0.0f, 0.85f, 1.16f);
    }
    int spots = int(math::clamped(path.length / 2.1f, 1, 24));
    for (int spot = 0; spot < spots; ++spot)
    {
        float at   = path.length * (spot + 0.5f) / spots;
        float side = -half + 0.75f;
        float draw = path.chance(spot);
        if (draw > given.machines)
        {
            continue;
        }
        if (draw < given.machines * 0.45f)
        {
            path.box(given.tank, at - 0.55f, at + 0.55f, side, 0.18f, 1.0f, 1.25f + path.chance(spot + 50) * 0.7f);
            path.box(given.steel, at - 0.6f, at - 0.45f, side, 0, 1.08f, 1.0f);
            path.box(given.steel, at + 0.45f, at + 0.6f, side, 0, 1.08f, 1.0f);
            path.box(given.duct, at - 0.1f, at + 0.1f, side + 0.2f, 1.2f, 0.2f, path.tall - 0.6f);
        }
        else
        {
            path.box(given.casing, at - 0.75f, at + 0.75f, side, 0.1f, 0.95f, 1.15f);
            path.box(given.grille, at - 0.62f, at + 0.62f, side - 0.46f, 0.25f, 0.06f, 0.85f);
            for (int slat = 0; slat < 7; ++slat)
            {
                path.box(given.casing, at - 0.64f, at + 0.64f, side - 0.49f, 0.27f + slat * 0.12f, 0.05f, 0.05f);
            }
        }
    }
    path.ball(given.warning, path.level(path.length * 0.5f, -half, 1.16f), 0.11f);
}

content::finish sheet_of(part::patched_room given, strand path, int number)
{
    float draw = path.chance(number);
    return draw < 0.42f ? given.sheet_1 : draw < 0.7f ? given.sheet_2 : draw < 0.84f ? given.sheet_3 : draw < 0.93f ? given.sheet_4 : given.boards;
}

void build_patched_room(part::patched_room given, strand path)
{
    float half = path.broad * 0.5f;
    path.box(given.boards, 0, path.length, 0, -0.1f, path.broad, 0.1f);
    path.box(given.dark_glass, 0, path.length - (path.is_jutting ? 0.06f : 0.0f), 0, 0, path.broad - 0.16f, path.tall - 0.12f);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        float at     = 0;
        int   number = (edge + 1) * 500;
        float window = path.length * (0.3f + 0.35f * path.chance(number + 400));
        while (at < path.length)
        {
            float width = math::minimum(0.62f + path.chance(number) * 0.5f, path.length - at);
            float up    = -0.3f + path.chance(number + 100) * 0.25f;
            float top   = path.tall + (edge > 0 ? 0.3f : 0.0f) + jitter(path, number + 200, 0.06f);
            float side  = edge * (half + path.chance(number + 300) * 0.06f);
            if (width > 0.1f && (window < at || window >= at + width || width < 0.5f))
            {
                upright(path, sheet_of(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, top - up, 0.03f);
            }
            else if (width > 0.1f)
            {
                upright(path, sheet_of(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, 0.95f - up, 0.03f);
                upright(path, sheet_of(given, path, number + 701), at + width * 0.5f, side, 1.7f, width + 0.06f, top - 1.7f, 0.03f);
                upright(path, path.chance(number + 800) < given.lit ? given.dim_glass : given.dark_glass, at + width * 0.5f, edge * (half - 0.05f), 0.9f, width, 0.85f, 0.02f);
                upright(path, given.poles, at + width * 0.5f, side + edge * 0.02f, 0.9f, 0.04f, 0.85f, 0.04f);
                path.box(given.boards, at - 0.08f, at + width + 0.08f, side + edge * 0.05f, 0.88f, 0.14f, 0.05f);
                path.box(given.boards, at - 0.08f, at + width + 0.08f, side + edge * 0.14f, 1.72f, 0.36f, 0.03f);
            }
            at += width;
            ++number;
        }
    }
    if (path.is_jutting)
    {
        float side   = -half;
        int   number = 3000;
        while (side < half)
        {
            float width = math::minimum(0.7f + path.chance(number) * 0.45f, half - side);
            float up    = -0.3f + path.chance(number + 100) * 0.2f;
            path.box(sheet_of(given, path, number + 700), path.length, path.length + 0.03f + path.chance(number + 300) * 0.05f, side + width * 0.5f, up, width + 0.05f, path.tall + 0.3f * (side + width * 0.5f + half) / path.broad - up);
            side += width;
            ++number;
        }
        float wide   = math::minimum(0.9f, path.broad * 0.4f);
        float middle = jitter(path, 3400, math::maximum(half - wide * 0.5f - 0.25f, 0));
        path.box(path.chance(3401) < given.lit ? given.dim_glass : given.dark_glass, path.length + 0.05f, path.length + 0.1f, middle, 0.95f, wide, 0.85f);
        for (int edge = -1; edge <= 1; ++edge)
        {
            path.box(given.boards, path.length + 0.05f, path.length + 0.13f, middle + edge * wide * 0.5f, 0.9f, 0.06f, 0.95f);
        }
        path.box(given.boards, path.length + 0.05f, path.length + 0.17f, middle, 0.88f, wide + 0.2f, 0.06f);
        path.box(given.boards, path.length + 0.05f, path.length + 0.4f, middle, 1.82f, wide + 0.3f, 0.04f);
    }

    float ends   = path.length + (path.is_jutting ? 0.3f : 0.0f);
    float at     = 0;
    int   number = 2000;
    float slope  = 0.35f;
    while (at < ends)
    {
        float width = math::minimum(0.8f + path.chance(number) * 0.5f, ends - at);
        float lift  = path.chance(number + 100) * 0.08f;
        float over  = 0.25f + path.chance(number + 200) * 0.3f;
        path.beam(sheet_of(given, path, number + 700), path.level(at + width * 0.5f, -half - over, path.tall + 0.02f + lift), path.level(at + width * 0.5f, half + 0.3f, path.tall + slope + lift), width + 0.08f, 0.03f);
        at += width;
        ++number;
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.poles, 0, path.length, edge * half * 0.8f, -0.24f, 0.1f, 0.14f);
        add_struts(path, given.poles, edge * half * 0.8f, 1.15f + path.chance(edge + 5000) * 0.35f, 0.09f);
    }
    float tank = path.length * (0.35f + path.chance(6000) * 0.3f);
    if (path.chance(6001) < 0.6f && path.length > 1.5f)
    {
        path.box(given.sheet_2, tank - 0.5f, tank + 0.5f, 0.2f, path.tall + 0.35f, 0.9f, 0.85f);
        path.box(given.poles, tank - 0.55f, tank + 0.55f, 0.2f, path.tall + 0.7f, 0.95f, 0.05f);
    }
}

void build_plank_walk(part::plank_walk given, strand path)
{
    float half   = path.broad * 0.5f;
    int   planks = int(math::clamped(math::round(path.broad / 0.27f), 2, 12));
    float width  = path.broad / planks;
    for (int plank = 0; plank < planks; ++plank)
    {
        float at     = 0;
        int   number = plank * 40;
        while (at < path.length)
        {
            float length = math::minimum(2.2f + path.chance(number) * 1.6f, path.length - at);
            path.box(given.boards, math::maximum(at - 0.12f, 0), at + length, -half + width * (plank + 0.5f) + jitter(path, number + 9, 0.015f), -0.05f + (number % 2) * 0.03f + path.chance(number + 5) * 0.01f, width - 0.02f, 0.04f);
            at += length;
            ++number;
        }
    }
    int   bays = int(math::clamped(math::round(path.length / 1.9f), 1, 30));
    float bay  = (path.length - 0.4f) / bays;
    for (int index = 0; index <= bays; ++index)
    {
        float at = 0.2f + bay * index;
        path.box(given.poles, at - 0.03f, at + 0.03f, 0, -0.12f, path.broad + 0.4f, 0.06f);
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.box(given.poles, at - 0.025f, at + 0.025f, edge * (half + 0.06f), -0.2f, 0.05f, 1.3f + path.chance(index + 900) * 0.15f);
        }
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.poles, 0, path.length, edge * (half + 0.06f), -0.18f, 0.06f, 0.06f);
        path.box(given.poles, 0, path.length, edge * (half + 0.1f), 1.0f, 0.045f, 0.045f);
        path.box(given.poles, 0, path.length, edge * (half + 0.1f), 0.5f, 0.04f, 0.04f);
        add_struts(path, given.poles, edge * (half + 0.06f), 0.9f, 0.05f);
    }
}
