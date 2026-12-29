void Upright(strand path, content::finish finish, float at, float side, float up, float width, float height, float thickness)
{
    path.beam(finish, path.level(at, side, up), path.level(at, side, up + height), width, thickness, path.level(at, 1) - path.level(at));
}

float Jitter(strand path, int number, float most)
{
    return (path.chance(number) * 2 - 1) * most;
}

void AddStruts(strand path, content::finish steel, float side, float drop, float thickness)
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

void AddRoofBoxes(strand path, content::finish casing, content::finish grille, content::finish steel, float up, float share)
{
    int spots = int(path.length / 2.4f);
    for (int spot = 0; spot < spots; ++spot)
    {
        if (path.chance(7000 + spot) >= share)
        {
            continue;
        }
        float at   = path.length * (spot + 0.5f) / spots + Jitter(path, 7100 + spot, 0.3f);
        float side = Jitter(path, 7200 + spot, path.broad * 0.22f);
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

void AddPlate(strand path, content::finish finish, float at, float side, float up, float width, float height, float depth, float cut)
{
    vector3 middle = path.level(at, side, up + height * 0.5f);
    vector3 aside  = path.level(at, 1) - path.level(at);
    path.beam(finish, middle - aside * (depth * 0.5f), middle + aside * (depth * 0.5f), width, height, vector3(0, 1, 0), cut);
}

void AddSlack(strand path, content::finish finish, float from, float to, float side, float up, float drop, float thickness)
{
    vector3 last = path.level(from, side, up);
    for (int step = 1; step <= 8; ++step)
    {
        float   share = step / 8.0f;
        vector3 next  = path.level(from + (to - from) * share, side, up - 4 * drop * share * (1 - share));
        path.beam(finish, last, next, thickness, thickness);
        last = next;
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
            AddWindows(given, path, level * storey, storey, edge * half, level * 64 + (edge + 1) * 512);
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
            AddStruts(path, given.steel, edge * half * 0.62f, given.brace, 0.18f);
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
    AddRoofBoxes(path, given.walls, given.dark_glass, given.steel, path.tall + 0.2f, 0.5f);
}

void AddWindows(part::hung_rooms given, strand path, float floor, float storey, float side, int seed)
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
        AddStruts(path, given.steel, edge * half * 0.55f, 1.2f, 0.12f);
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

content::finish SheetOf(part::patched_room given, strand path, int number)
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
            float top   = path.tall + (edge > 0 ? 0.3f : 0.0f) + Jitter(path, number + 200, 0.06f);
            float side  = edge * (half + path.chance(number + 300) * 0.06f);
            if (width > 0.1f && (window < at || window >= at + width || width < 0.5f))
            {
                Upright(path, SheetOf(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, top - up, 0.03f);
            }
            else if (width > 0.1f)
            {
                Upright(path, SheetOf(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, 0.95f - up, 0.03f);
                Upright(path, SheetOf(given, path, number + 701), at + width * 0.5f, side, 1.7f, width + 0.06f, top - 1.7f, 0.03f);
                Upright(path, path.chance(number + 800) < given.lit ? given.dim_glass : given.dark_glass, at + width * 0.5f, edge * (half - 0.05f), 0.9f, width, 0.85f, 0.02f);
                Upright(path, given.poles, at + width * 0.5f, side + edge * 0.02f, 0.9f, 0.04f, 0.85f, 0.04f);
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
            path.box(SheetOf(given, path, number + 700), path.length, path.length + 0.03f + path.chance(number + 300) * 0.05f, side + width * 0.5f, up, width + 0.05f, path.tall + 0.3f * (side + width * 0.5f + half) / path.broad - up);
            side += width;
            ++number;
        }
        float wide   = math::minimum(0.9f, path.broad * 0.4f);
        float middle = Jitter(path, 3400, math::maximum(half - wide * 0.5f - 0.25f, 0));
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
        path.beam(SheetOf(given, path, number + 700), path.level(at + width * 0.5f, -half - over, path.tall + 0.02f + lift), path.level(at + width * 0.5f, half + 0.3f, path.tall + slope + lift), width + 0.08f, 0.03f);
        at += width;
        ++number;
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.poles, 0, path.length, edge * half * 0.8f, -0.24f, 0.1f, 0.14f);
        AddStruts(path, given.poles, edge * half * 0.8f, 1.15f + path.chance(edge + 5000) * 0.35f, 0.09f);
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
            path.box(given.boards, math::maximum(at - 0.12f, 0), at + length, -half + width * (plank + 0.5f) + Jitter(path, number + 9, 0.015f), -0.05f + (number % 2) * 0.03f + path.chance(number + 5) * 0.01f, width - 0.02f, 0.04f);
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
        AddStruts(path, given.poles, edge * (half + 0.06f), 0.9f, 0.05f);
    }
}

void build_light_tube(part::light_tube given, strand path)
{
    float half = path.broad * 0.5f;
    float cut  = math::minimum(path.broad, path.tall) * 0.27f;
    int   ribs = int(math::clamped(math::round(path.length / given.rib), 2, 48));
    float gap  = path.length / ribs;

    path.box(given.glass, 0, path.length, 0, 0, path.broad, path.tall, cut);
    path.box(given.hull, 0, path.length, 0, -0.34f, path.broad * 0.5f, 0.5f, 0.14f);
    path.box(given.hull, 0, path.length, 0, path.tall - 0.1f, path.broad * 0.5f, 0.3f, 0.1f);
    for (int rib = 1; rib < ribs; ++rib)
    {
        path.box(given.hull, gap * rib - 0.1f, gap * rib + 0.1f, 0, -0.12f, path.broad + 0.24f, path.tall + 0.24f, cut + 0.08f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.hull, 0, path.length, edge * half, path.tall * 0.36f, 0.16f, 0.26f, 0.05f);
        for (int rib = 0; rib < ribs; ++rib)
        {
            float from = gap * rib + 0.24f;
            float to   = gap * (rib + 1) - 0.24f;
            float draw = path.chance(rib * 4 + edge + 1);
            if (draw < 0.2f)
            {
                continue;
            }
            float ends = draw < 0.55f ? from + (to - from) * 0.45f : to;
            path.box(given.light, from, ends, edge * (half + 0.03f), path.tall * 0.36f + 0.36f, 0.05f, 0.07f);
            if (draw > 0.7f)
            {
                path.box(given.light, from, from + 0.07f, edge * (half + 0.03f), path.tall * 0.36f + 0.36f, 0.05f, 0.42f);
            }
            path.beam(given.light, path.level(from, edge * (half - cut * 0.5f), path.tall - cut * 0.5f), path.level(from + (to - from) * 0.6f, edge * (half - cut * 0.5f), path.tall - cut * 0.5f), 0.09f, 0.06f, path.level(from, edge, 1) - path.level(from));
        }
    }
    for (int end = 0; end < 2; ++end)
    {
        float wall = end * path.length;
        float into = end == 0 ? 1.0f : -1.0f;
        path.box(given.hull, wall, wall + into * 0.9f, 0, -0.3f, path.broad + 0.7f, path.tall + 0.6f, cut + 0.2f);
        path.box(given.light, wall + into * 0.9f, wall + into * 0.96f, 0, -0.2f, path.broad + 0.46f, path.tall + 0.4f, cut + 0.14f);
        path.box(given.hull, wall + into * 0.96f, wall + into * 1.2f, 0, -0.24f, path.broad + 0.56f, path.tall + 0.48f, cut + 0.16f);
    }
    path.place(given.lamp, path.level(path.length * 0.5f, 0, -0.38f), path.yaw(0));
}

void AddLouvres(strand path, content::finish paint, content::finish hull, float at, float side, float up, float width, float height)
{
    float edge  = side < 0 ? -1.0f : 1.0f;
    int   slats = int(math::clamped(height / 0.24f, 3, 40));
    float step  = (height - 0.3f) / slats;
    AddPlate(path, paint, at, side - edge * 0.1f, up, width, height, 0.3f, math::minimum(width, height) * 0.16f);
    AddPlate(path, hull, at, side - edge * 0.06f, up + 0.14f, width - 0.28f, height - 0.28f, 0.26f, math::minimum(width, height) * 0.13f);
    for (int slat = 0; slat < slats; ++slat)
    {
        bool  narrow = slat == 0 || slat == slats - 1;
        float reach  = width * 0.5f - (narrow ? 0.42f : 0.22f);
        path.box(paint, at - reach, at + reach, side + edge * 0.07f, up + 0.18f + step * slat, 0.1f, step * 0.8f);
    }
}

void build_hull_block(part::hull_block given, strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(math::clamped(math::round(path.length / 3.1f), 1, 12));
    float bay  = path.length / bays;
    int   sign = bays == 1 ? -1 : int(path.chance(1) * bays);
    float room = path.tall - 1.9f;

    path.box(given.hull, 0, path.length, 0, 0.3f, path.broad - 0.7f, path.tall - 0.6f);
    path.box(given.hull, 0, path.length, 0, -0.1f, path.broad, 0.85f, 0.3f);
    path.box(given.hull, 0, path.length, 0, path.tall - 0.8f, path.broad, 0.85f, 0.3f);
    path.box(given.paint, 0, path.length, 0, path.tall - 0.95f, path.broad - 0.24f, 0.1f);
    path.box(given.light, 0.3f, path.length - 0.3f, 0, 0.78f, path.broad - 0.52f, 0.06f);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        float side = edge * (half - 0.32f);
        for (int index = 0; index <= bays; ++index)
        {
            path.box(given.hull, bay * index - 0.22f, bay * index + 0.22f, edge * (half - 0.28f), 0.4f, 0.5f, path.tall - 0.8f, 0.12f);
        }
        for (int index = 0; index < bays; ++index)
        {
            float middle = bay * (index + 0.5f);
            if (index == sign)
            {
                path.box(given.hull, middle - bay * 0.5f, middle + bay * 0.5f, side, 0.7f, 0.3f, path.tall - 1.5f);
                int number = 1 + int(path.chance(2) * 98);
                path.write(given.mark, (number < 10 ? "0" : "") + number, middle, edge * (half - 0.14f), 0.95f + room * 0.5f - math::minimum(room * 0.62f, 1.7f) * 0.5f, math::minimum(room * 0.62f, 1.7f), 0.06f);
                continue;
            }
            float column = 0.42f;
            float wide   = bay - 0.62f - column;
            float turned = (index + edge) % 2 == 0 ? 1.0f : -1.0f;
            AddLouvres(path, given.paint, given.hull, middle + turned * column * 0.55f, side, 0.95f, wide, room);
            for (int lit = 0; lit < int(room / 0.42f); ++lit)
            {
                float draw = path.chance(100 + index * 40 + lit + (edge + 1) * 700);
                path.box(draw < given.lit ? given.window : given.dark_glass, middle - turned * (wide * 0.5f + 0.02f) - 0.13f, middle - turned * (wide * 0.5f + 0.02f) + 0.13f, side + edge * 0.0f, 1.0f + lit * 0.42f, 0.4f, 0.26f);
            }
        }
    }
    if (path.is_jutting)
    {
        AddFront(given, path, room);
    }
    path.box(given.hull, 0, path.length, 0, -0.42f, path.broad * 0.42f, 0.5f, 0.12f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.duct, 0, path.length - (path.is_jutting ? 0.5f : 0.0f), edge * half * 0.62f, -0.5f, 0.42f, 0.42f, 0.21f);
        for (int index = 0; index < bays; ++index)
        {
            path.box(given.hull, bay * (index + 0.5f) - 0.09f, bay * (index + 0.5f) + 0.09f, edge * half * 0.62f, -0.56f, 0.54f, 0.54f, 0.12f);
        }
    }
    for (int index = 0; index < bays; ++index)
    {
        path.box(given.light, bay * index + 0.5f, bay * (index + 1) - 0.5f, 0, -0.45f, 0.1f, 0.05f);
    }
    AddRoofBoxes(path, given.hull, given.dark_glass, given.hull, path.tall + 0.02f, 0.5f);
}

void AddFront(part::hull_block given, strand path, float room)
{
    int   plates = int(math::clamped(math::round((path.broad - 0.8f) / 2.0f), 1, 6));
    float wide   = (path.broad - 0.8f) / plates;
    path.box(given.hull, path.length - 0.3f, path.length + 0.02f, 0, 0.3f, path.broad - 0.5f, path.tall - 0.6f, 0.2f);
    for (int plate = 0; plate < plates; ++plate)
    {
        float side = -path.broad * 0.5f + 0.4f + wide * (plate + 0.5f);
        path.box(given.paint, path.length, path.length + 0.1f, side, 0.95f, wide - 0.24f, room, 0.3f);
        for (int row = 0; row < int((room - 0.4f) / 0.5f); ++row)
        {
            path.box(path.chance(900 + plate * 20 + row) < given.lit ? given.window : given.dark_glass, path.length + 0.06f, path.length + 0.14f, side, 1.2f + row * 0.5f, wide - 0.9f, 0.28f);
        }
    }
}

void build_red_girder(part::red_girder given, strand path)
{
    float half = path.broad * 0.5f;
    int   ribs = int(math::clamped(math::round(path.length / 1.3f), 2, 60));
    float gap  = path.length / ribs;

    path.box(given.hull, 0, path.length, 0, 0.1f, path.broad - 0.56f, path.tall - 0.2f);
    path.box(given.hull, 0, path.length, 0, path.tall - 0.16f, path.broad, 0.16f);
    path.box(given.belly, 0, path.length, 0, 0, path.broad, 0.16f, 0.06f);
    for (int rib = 0; rib <= ribs; ++rib)
    {
        path.box(given.hull, gap * rib - 0.05f, gap * rib + 0.05f, 0, 0.12f, path.broad - 0.1f, path.tall - 0.26f);
        path.box(given.belly, gap * rib - 0.07f, gap * rib + 0.07f, 0, -0.08f, path.broad - 0.5f, 0.1f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.light, 0.2f, path.length - 0.2f, edge * (half - 0.16f), -0.045f, 0.07f, 0.06f);
        path.box(given.hull, 0, path.length, edge * (half - 0.05f), path.tall + 0.95f, 0.06f, 0.06f);
        path.box(given.hull, 0, path.length, edge * (half - 0.05f), path.tall + 0.5f, 0.04f, 0.04f);
        for (int rib = 0; rib <= ribs; ++rib)
        {
            path.box(given.hull, gap * rib - 0.03f, gap * rib + 0.03f, edge * (half - 0.05f), path.tall, 0.06f, 1.0f);
            if (rib < ribs && rib % 2 == 0)
            {
                path.box(given.light, gap * (rib + 0.5f) - 0.09f, gap * (rib + 0.5f) + 0.09f, edge * (half - 0.26f), path.tall * 0.5f - 0.05f, 0.08f, 0.1f);
            }
        }
        path.box(given.pipe, 0, path.length, edge * (half - 0.45f), path.tall + 0.02f, 0.3f, 0.3f, 0.15f);
    }
    for (int cable = 0; cable < given.cables; ++cable)
    {
        float from = path.length * path.chance(300 + cable) * 0.35f;
        float to   = path.length * (0.65f + path.chance(320 + cable) * 0.35f);
        AddSlack(path, given.cable, from, to, Jitter(path, 340 + cable, half * 0.8f), -0.02f, (to - from) * (0.05f + path.chance(360 + cable) * 0.07f), 0.045f);
    }
    for (int end = 0; end < 2; ++end)
    {
        float wall = end * path.length;
        path.box(given.hull, wall, wall + (end == 0 ? 0.55f : -0.55f), 0, -0.4f, path.broad + 0.4f, path.tall + 0.6f, 0.2f);
    }
}

float CanopyHeight(strand path, float share)
{
    return path.is_jutting ? path.tall * math::power(math::maximum(1 - share * share, 0), 0.5) : path.tall * 0.8f * 4 * share * (1 - share);
}

void AddArch(strand path, content::finish finish, float side, float up, float width, float height, float share)
{
    int steps = 12;
    for (int step = 0; step < steps; ++step)
    {
        float from = float(step) / steps;
        float to   = from + share / steps;
        path.beam(finish, path.level(path.length * from, side, CanopyHeight(path, from) + up), path.level(path.length * to, side, CanopyHeight(path, to) + up), width, height);
    }
}

void build_lit_canopy(part::lit_canopy given, strand path)
{
    float half = path.broad * 0.5f;
    int   ribs = int(math::clamped(math::round(path.broad / given.rib), 1, 24));
    float gap  = path.broad / ribs;

    AddArch(path, given.hull, 0, 0.16f, path.broad, 0.1f, 1.04f);
    AddArch(path, given.panel, 0, 0.05f, path.broad - 0.1f, 0.05f, 0.7f);
    for (int rib = 0; rib <= ribs; ++rib)
    {
        AddArch(path, given.hull, -half + gap * rib, 0, 0.2f, 0.44f, 1.04f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        AddArch(path, given.paint, edge * (half + 0.1f), 0.06f, 0.14f, 0.6f, 1.05f);
        AddArch(path, given.light, edge * (half + 0.18f), 0.1f, 0.05f, 0.07f, 1.02f);
    }
    if (path.is_jutting)
    {
        path.box(given.hull, path.length - 0.12f, path.length + 0.2f, 0, -0.55f, path.broad + 0.4f, 0.75f, 0.14f);
        path.box(given.paint, path.length + 0.1f, path.length + 0.24f, 0, -0.42f, path.broad + 0.1f, 0.5f, 0.1f);
        path.box(given.light, path.length - 0.05f, path.length + 0.02f, 0, -0.6f, path.broad - 0.2f, 0.06f);
    }
    path.place(given.lamp, path.level(path.length * 0.5f, 0, CanopyHeight(path, 0.5f) - 0.1f), path.yaw(0));
}

void build_news_bridge(part::news_bridge given, strand path)
{
    float half   = path.broad * 0.5f;
    float low    = (path.tall - given.band) * 0.5f;
    float free   = path.length - 1.4f;
    int   boards = int(math::clamped(math::round(free / 40), 1, 4));
    float wide   = free / boards;
    vector3 side = path.level(0, 1) - path.level(0);

    path.box(given.hull, 0, path.length, 0, 0.1f, path.broad - 0.3f, path.tall - 0.2f);
    path.box(given.frame, 0, path.length, 0, -0.12f, path.broad + 0.4f, low + 0.17f, math::minimum(low * 0.45f, 0.22f));
    path.box(given.frame, 0, path.length, 0, path.tall - low - 0.05f, path.broad + 0.4f, low + 0.15f, math::minimum(low * 0.45f, 0.22f));
    path.box(given.light, 0.5f, path.length - 0.5f, 0, -0.17f, path.broad * 0.5f, 0.07f);
    for (int board = 0; board < boards; ++board)
    {
        float middle = 0.7f + wide * (board + 0.5f);
        path.beam(given.words, path.level(middle, 0, low + given.band), path.level(middle, 0, low), wide - 0.3f, path.broad, side);
    }
    for (int post = 0; post <= boards; ++post)
    {
        path.box(given.frame, 0.7f + wide * post - 0.15f, 0.7f + wide * post + 0.15f, 0, 0, path.broad + 0.24f, path.tall, 0.08f);
    }
    for (int end = 0; end < 2; ++end)
    {
        float wall = end * path.length;
        float into = end == 0 ? 1.0f : -1.0f;
        path.box(given.hull, wall, wall + into * 0.75f, 0, -0.4f, path.broad + 0.8f, path.tall + 0.8f, 0.25f);
    }
    int arms = int(math::clamped(path.length / 3.2f, 1, 16));
    for (int arm = 0; arm < arms; ++arm)
    {
        float at = path.length * (arm + 0.5f) / arms;
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.beam(given.hull, path.level(at, edge * half * 0.5f, path.tall + 0.05f), path.level(at, edge * (half + 0.75f), path.tall + 0.55f), 0.07f, 0.07f);
            path.box(given.hull, at - 0.28f, at + 0.28f, edge * (half + 0.75f), path.tall + 0.42f, 0.24f, 0.2f, 0.05f);
            path.box(given.light, at - 0.22f, at + 0.22f, edge * (half + 0.72f), path.tall + 0.4f, 0.14f, 0.03f);
        }
    }
    path.place(given.lamp, path.level(path.length * 0.5f, 0, -0.3f), path.yaw(0));
}

void build_power_trunk(part::power_trunk given, strand path)
{
    int   ducts = int(math::clamped(path.broad / 1.25f, 1, 5));
    float size  = math::minimum(path.broad / ducts * 0.9f, path.tall * 0.62f);
    int   rings = int(math::clamped(math::round(path.length / 2.2f), 2, 40));
    float gap   = path.length / rings;

    for (int duct = 0; duct < ducts; ++duct)
    {
        float side = path.broad * ((duct + 0.5f) / ducts - 0.5f);
        path.box(duct % 2 == 0 ? given.duct : given.paint, 0, path.length, side, 0.1f, size, size, size * 0.5f);
        for (int ring = 0; ring <= rings; ++ring)
        {
            path.box(given.hull, gap * ring - 0.09f, gap * ring + 0.09f, side, 0.02f, size + 0.16f, size + 0.16f, (size + 0.16f) * 0.5f);
            if (ring == rings || (path.chance(ring * 7 + duct) > given.lit))
            {
                continue;
            }
            for (int dash = 0; dash < 5; ++dash)
            {
                float at = gap * (ring + 0.22f + dash * 0.14f);
                for (int edge = -1; edge <= 1; edge += 2)
                {
                    path.beam(given.light, path.level(at, side + edge * size * 0.36f, 0.1f + size * 0.14f), path.level(at + gap * 0.07f, side + edge * size * 0.36f, 0.1f + size * 0.14f), 0.1f, 0.06f, path.level(at, edge, -1) - path.level(at));
                }
            }
        }
    }
    for (int ring = 0; ring <= rings; ring += 2)
    {
        path.box(given.hull, gap * ring - 0.16f, gap * ring + 0.16f, 0, -0.22f, path.broad + 0.3f, 0.3f, 0.06f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.box(given.hull, 0, path.length, edge * path.broad * 0.36f, -0.3f, 0.18f, 0.24f);
    }
    float top  = 0.1f + size;
    int   sets = int(math::clamped(path.length / 7, 1, 5));
    for (int index = 0; index < sets; ++index)
    {
        float middle = path.length * (index + 0.5f) / sets;
        path.box(given.hull, middle - 1.1f, middle + 1.1f, 0, top - 0.12f, path.broad * 0.72f, 0.55f, 0.12f);
        for (int fin = 0; fin < 9; ++fin)
        {
            path.box(given.hull, middle - 1.0f + fin * 0.25f - 0.03f, middle - 1.0f + fin * 0.25f + 0.03f, 0, top - 0.05f, path.broad * 0.72f + 0.3f, 0.4f);
        }
        for (int coil = -1; coil <= 1; ++coil)
        {
            vector3 foot = path.level(middle + coil * 0.7f, 0, top + 0.4f);
            for (int disc = 0; disc < 5; ++disc)
            {
                float wide = disc % 2 == 0 ? 0.42f : 0.26f;
                path.beam(disc == 3 ? given.arc : given.hull, foot + vector3(0, disc * 0.14f, 0), foot + vector3(0, disc * 0.14f + 0.14f, 0), wide, wide, path.level(0, 1) - path.level(0), wide * 0.5f);
            }
            AddSlack(path, given.cable, middle + coil * 0.7f, coil <= 0 ? 0.0f : path.length, coil * path.broad * 0.2f, top + 1.08f, 0.35f, 0.05f);
        }
    }
}
