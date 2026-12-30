void Upright(Strand path, Content::Finish finish, float at, float side, float up, float width, float height, float thickness)
{
    path.Beam(finish, path.Level(at, side, up), path.Level(at, side, up + height), width, thickness, path.Level(at, 1) - path.Level(at));
}

float Jitter(Strand path, int number, float most)
{
    return (path.Chance(number) * 2 - 1) * most;
}

void AddStruts(Strand path, Content::Finish steel, float side, float drop, float thickness)
{
    float reach = Math::Minimum(path.length * 0.42f, drop * 1.1f);
    path.Beam(steel, path.Level(0.1f, side, -drop), path.Level(0.1f + reach, side, -0.1f), thickness, thickness);
    path.Box(steel, 0.05f, 0.22f, side, -drop - 0.25f, thickness * 2.2f, drop);
    if (!path.is_jutting)
    {
        path.Beam(steel, path.Level(path.length - 0.1f, side, -drop), path.Level(path.length - 0.1f - reach, side, -0.1f), thickness, thickness);
        path.Box(steel, path.length - 0.22f, path.length - 0.05f, side, -drop - 0.25f, thickness * 2.2f, drop);
    }
}

void AddRoofBoxes(Strand path, Content::Finish casing, Content::Finish grille, Content::Finish steel, float up, float share)
{
    int spots = int(path.length / 2.4f);
    for (int spot = 0; spot < spots; ++spot)
    {
        if (path.Chance(7000 + spot) >= share)
        {
            continue;
        }
        float at   = path.length * (spot + 0.5f) / spots + Jitter(path, 7100 + spot, 0.3f);
        float side = Jitter(path, 7200 + spot, path.broad * 0.22f);
        float size = 0.8f + path.Chance(7300 + spot) * 0.5f;
        float high = 0.7f + path.Chance(7400 + spot) * 0.4f;
        path.Box(steel, at - size * 0.4f, at + size * 0.4f, side, up, 0.5f, 0.14f);
        path.Box(casing, at - size * 0.5f, at + size * 0.5f, side, up + 0.12f, 0.75f, high);
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.Box(grille, at - size * 0.38f, at + size * 0.38f, side + edge * 0.37f, up + 0.24f, 0.04f, high - 0.24f);
            for (int slat = 0; slat < 5; ++slat)
            {
                path.Box(casing, at - size * 0.4f, at + size * 0.4f, side + edge * 0.39f, up + 0.26f + slat * (high - 0.24f) / 5, 0.05f, 0.05f);
            }
        }
    }
}

void AddPlate(Strand path, Content::Finish finish, float at, float side, float up, float width, float height, float depth, float cut)
{
    Vector3 middle = path.Level(at, side, up + height * 0.5f);
    Vector3 aside  = path.Level(at, 1) - path.Level(at);
    path.Beam(finish, middle - aside * (depth * 0.5f), middle + aside * (depth * 0.5f), width, height, Vector3(0, 1, 0), cut);
}

void AddSlack(Strand path, Content::Finish finish, float from, float to, float side, float up, float drop, float thickness)
{
    Vector3 last = path.Level(from, side, up);
    for (int step = 1; step <= 8; ++step)
    {
        float   share = step / 8.0f;
        Vector3 next  = path.Level(from + (to - from) * share, side, up - 4 * drop * share * (1 - share));
        path.Beam(finish, last, next, thickness, thickness);
        last = next;
    }
}

void BuildHungRooms(Part::HungRooms given, Strand path)
{
    int   storeys = int(Math::Clamped(Math::Round(path.tall / given.storey), 1, 12));
    float storey  = path.tall / storeys;
    float half    = path.broad * 0.5f;

    path.Box(given.walls, 0, path.length, 0, 0, path.broad, path.tall);
    path.Box(given.trim, 0, path.length + (path.is_jutting ? 0.12f : 0.0f), 0, -0.16f, path.broad + 0.3f, 0.3f);
    path.Box(given.trim, 0, path.length + (path.is_jutting ? 0.12f : 0.0f), 0, path.tall - 0.1f, path.broad + 0.34f, 0.32f);

    for (int level = 0; level < storeys; ++level)
    {
        if (level > 0)
        {
            path.Box(given.trim, 0, path.length, 0, level * storey - 0.09f, path.broad + 0.2f, 0.18f);
        }
        for (int edge = -1; edge <= 1; edge += 2)
        {
            AddWindows(given, path, level * storey, storey, edge * half, level * 64 + (edge + 1) * 512);
        }
        if (path.is_jutting)
        {
            path.Box(given.steel, path.length, path.length + 0.07f, 0, level * storey + 0.85f, path.broad - 0.7f, 1.5f);
            path.Box(path.Chance(level + 4000) < given.lit ? given.lit_glass : given.dark_glass, path.length + 0.05f, path.length + 0.09f, 0, level * storey + 0.95f, path.broad - 0.9f, 1.3f);
            int panes = int(Math::Clamped(Math::Round((path.broad - 0.9f) / 0.95f), 1, 12));
            for (int pane = 1; pane < panes; ++pane)
            {
                path.Box(given.steel, path.length + 0.05f, path.length + 0.13f, (path.broad - 0.9f) * (float(pane) / panes - 0.5f), level * storey + 0.95f, 0.06f, 1.3f);
            }
        }
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.steel, 0, path.length, edge * half * 0.62f, -0.5f, 0.2f, 0.36f);
        if (given.brace > 0)
        {
            AddStruts(path, given.steel, edge * half * 0.62f, given.brace, 0.18f);
        }
    }
    int ribs = int(Math::Clamped(Math::Round(path.length / 1.5f), 1, 40));
    for (int rib = 0; rib <= ribs; ++rib)
    {
        path.Box(given.steel, path.length * rib / ribs - 0.06f, path.length * rib / ribs + 0.06f, 0, -0.32f, path.broad + 0.1f, 0.18f);
    }
    int lamps = given.lamp_every <= 0 ? 0 : int(Math::Clamped(Math::Round(path.length / given.lamp_every), 1, 12));
    for (int lamp = 0; lamp < lamps; ++lamp)
    {
        path.Place(given.lamp, path.Level(path.length * (lamp + 0.5f) / lamps, 0, -0.34f), path.Yaw(0));
    }
    AddRoofBoxes(path, given.walls, given.dark_glass, given.steel, path.tall + 0.2f, 0.5f);
}

void AddWindows(Part::HungRooms given, Strand path, float floor, float storey, float side, int seed)
{
    float edge  = side < 0 ? -1.0f : 1.0f;
    float first = 0.35f;
    float last  = path.length - 0.35f;
    int   bays  = int(Math::Clamped(Math::Round((last - first) / given.bay), 1, 40));
    float bay   = (last - first) / bays;
    float sill  = floor + 0.85f;
    float high  = Math::Minimum(storey - 1.35f, 1.6f);

    path.Box(given.steel, first, last, side + edge * 0.02f, sill - 0.1f, 0.24f, 0.1f);
    path.Box(given.steel, first, last, side + edge * 0.02f, sill + high, 0.24f, 0.1f);
    for (int index = 0; index < bays; ++index)
    {
        float from = first + bay * index;
        float draw = path.Chance(seed + index);
        path.Box(given.steel, from - 0.05f, from + 0.05f, side + edge * 0.02f, sill, 0.2f, high);
        if (draw < given.shut)
        {
            path.Box(given.shutter, from + 0.05f, from + bay - 0.05f, side, sill, 0.14f, high);
        }
        else
        {
            bool shines = draw < given.shut + given.lit * (1 - given.shut);
            path.Box(shines ? given.lit_glass : given.dark_glass, from + 0.05f, from + bay - 0.05f, side, sill, 0.05f, high);
            path.Box(given.steel, from + bay * 0.5f - 0.02f, from + bay * 0.5f + 0.02f, side + edge * 0.02f, sill, 0.08f, high);
        }
    }
    path.Box(given.steel, last - 0.05f, last + 0.05f, side + edge * 0.02f, sill, 0.2f, high);
}

void BuildGlassWalk(Part::GlassWalk given, Strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(Math::Clamped(Math::Round(path.length / given.bay), 1, 40));
    float bay  = path.length / bays;

    path.Box(given.floor, 0, path.length, 0, -0.26f, path.broad, 0.26f);
    path.Box(given.floor, 0, path.length, 0, path.tall, path.broad + 0.1f, 0.16f);
    path.Box(given.steel, 0, path.length, 0, -0.62f, 0.34f, 0.4f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.glass, 0, path.length, edge * half, 0.35f, 0.03f, path.tall - 0.35f);
        path.Box(given.floor, 0, path.length, edge * half, 0, 0.08f, 0.35f);
        path.Box(given.steel, 0, path.length, edge * (half - 0.05f), 1.05f, 0.05f, 0.05f);
        path.Box(given.strip, 0.4f, path.length - 0.4f, edge * (half - 0.16f), path.tall - 0.06f, 0.07f, 0.05f);
        path.Box(given.steel, 0.3f, 0.75f, edge * (half + 0.1f), -0.5f, 0.3f, path.tall + 0.9f);
        path.Box(given.steel, path.length - 0.75f, path.length - 0.3f, edge * (half + 0.1f), -0.5f, 0.3f, path.tall + 0.9f);
        for (int index = 0; index <= bays; ++index)
        {
            path.Box(given.steel, bay * index - 0.05f, bay * index + 0.05f, edge * half, -0.26f, 0.14f, path.tall + 0.26f);
        }
        AddStruts(path, given.steel, edge * half * 0.55f, 1.2f, 0.12f);
    }
    path.Box(given.steel, 0.3f, 0.75f, 0, path.tall, path.broad + 0.5f, 0.4f);
    path.Box(given.steel, path.length - 0.75f, path.length - 0.3f, 0, path.tall, path.broad + 0.5f, 0.4f);
}

void BuildMachineDeck(Part::MachineDeck given, Strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(Math::Clamped(Math::Round(path.length / given.girder), 2, 60));
    float bay  = path.length / bays;

    path.Box(given.floor, 0, path.length, 0, -0.08f, path.broad, 0.08f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        float side = edge * (half - 0.07f);
        path.Box(given.steel, 0, path.length, side, -0.22f, 0.14f, 0.18f);
        path.Box(given.steel, 0, path.length, side, -0.1f - given.girder, 0.14f, 0.14f);
        path.Box(given.steel, 0, path.length, side, 1.05f, 0.05f, 0.05f);
        path.Box(given.steel, 0, path.length, side, 0.55f, 0.035f, 0.035f);
        for (int index = 0; index <= bays; ++index)
        {
            path.Box(given.steel, bay * index - 0.035f, bay * index + 0.035f, side, -given.girder, 0.07f, given.girder + (index % 2 == 0 ? 1.08f : 0.0f));
            if (index < bays)
            {
                float begins = index % 2 == 0 ? -given.girder : -0.15f;
                float ends   = index % 2 == 0 ? -0.15f : -given.girder;
                path.Beam(given.steel, path.Level(bay * index, side, begins), path.Level(bay * (index + 1), side, ends), 0.07f, 0.07f, path.Level(0, 1) - path.Level(0));
            }
        }
        path.Box(given.steel, 0.05f, 0.25f, side, -given.girder - 0.5f, 0.3f, given.girder + 0.7f);
        if (!path.is_jutting)
        {
            path.Box(given.steel, path.length - 0.25f, path.length - 0.05f, side, -given.girder - 0.5f, 0.3f, given.girder + 0.7f);
        }
    }
    float duct = half - 0.55f;
    path.Box(given.duct, 0, path.length - (path.is_jutting ? 0.4f : 0.0f), duct, 0.35f, 0.75f, 0.75f);
    for (int index = 0; index <= int(path.length / 1.8f); ++index)
    {
        path.Box(given.steel, index * 1.8f + 0.3f, index * 1.8f + 0.38f, duct, 0.0f, 0.85f, 1.16f);
    }
    int spots = int(Math::Clamped(path.length / 2.1f, 1, 24));
    for (int spot = 0; spot < spots; ++spot)
    {
        float at   = path.length * (spot + 0.5f) / spots;
        float side = -half + 0.75f;
        float draw = path.Chance(spot);
        if (draw > given.machines)
        {
            continue;
        }
        if (draw < given.machines * 0.45f)
        {
            path.Box(given.tank, at - 0.55f, at + 0.55f, side, 0.18f, 1.0f, 1.25f + path.Chance(spot + 50) * 0.7f);
            path.Box(given.steel, at - 0.6f, at - 0.45f, side, 0, 1.08f, 1.0f);
            path.Box(given.steel, at + 0.45f, at + 0.6f, side, 0, 1.08f, 1.0f);
            path.Box(given.duct, at - 0.1f, at + 0.1f, side + 0.2f, 1.2f, 0.2f, path.tall - 0.6f);
        }
        else
        {
            path.Box(given.casing, at - 0.75f, at + 0.75f, side, 0.1f, 0.95f, 1.15f);
            path.Box(given.grille, at - 0.62f, at + 0.62f, side - 0.46f, 0.25f, 0.06f, 0.85f);
            for (int slat = 0; slat < 7; ++slat)
            {
                path.Box(given.casing, at - 0.64f, at + 0.64f, side - 0.49f, 0.27f + slat * 0.12f, 0.05f, 0.05f);
            }
        }
    }
    path.Ball(given.warning, path.Level(path.length * 0.5f, -half, 1.16f), 0.11f);
}

Content::Finish SheetOf(Part::PatchedRoom given, Strand path, int number)
{
    float draw = path.Chance(number);
    return draw < 0.42f ? given.sheet_1 : draw < 0.7f ? given.sheet_2 : draw < 0.84f ? given.sheet_3 : draw < 0.93f ? given.sheet_4 : given.boards;
}

void BuildPatchedRoom(Part::PatchedRoom given, Strand path)
{
    float half = path.broad * 0.5f;
    path.Box(given.boards, 0, path.length, 0, -0.1f, path.broad, 0.1f);
    path.Box(given.dark_glass, 0, path.length - (path.is_jutting ? 0.06f : 0.0f), 0, 0, path.broad - 0.16f, path.tall - 0.12f);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        float at     = 0;
        int   number = (edge + 1) * 500;
        float window = path.length * (0.3f + 0.35f * path.Chance(number + 400));
        while (at < path.length)
        {
            float width = Math::Minimum(0.62f + path.Chance(number) * 0.5f, path.length - at);
            float up    = -0.3f + path.Chance(number + 100) * 0.25f;
            float top   = path.tall + (edge > 0 ? 0.3f : 0.0f) + Jitter(path, number + 200, 0.06f);
            float side  = edge * (half + path.Chance(number + 300) * 0.06f);
            if (width > 0.1f && (window < at || window >= at + width || width < 0.5f))
            {
                Upright(path, SheetOf(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, top - up, 0.03f);
            }
            else if (width > 0.1f)
            {
                Upright(path, SheetOf(given, path, number + 700), at + width * 0.5f, side, up, width + 0.06f, 0.95f - up, 0.03f);
                Upright(path, SheetOf(given, path, number + 701), at + width * 0.5f, side, 1.7f, width + 0.06f, top - 1.7f, 0.03f);
                Upright(path, path.Chance(number + 800) < given.lit ? given.dim_glass : given.dark_glass, at + width * 0.5f, edge * (half - 0.05f), 0.9f, width, 0.85f, 0.02f);
                Upright(path, given.poles, at + width * 0.5f, side + edge * 0.02f, 0.9f, 0.04f, 0.85f, 0.04f);
                path.Box(given.boards, at - 0.08f, at + width + 0.08f, side + edge * 0.05f, 0.88f, 0.14f, 0.05f);
                path.Box(given.boards, at - 0.08f, at + width + 0.08f, side + edge * 0.14f, 1.72f, 0.36f, 0.03f);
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
            float width = Math::Minimum(0.7f + path.Chance(number) * 0.45f, half - side);
            float up    = -0.3f + path.Chance(number + 100) * 0.2f;
            path.Box(SheetOf(given, path, number + 700), path.length, path.length + 0.03f + path.Chance(number + 300) * 0.05f, side + width * 0.5f, up, width + 0.05f, path.tall + 0.3f * (side + width * 0.5f + half) / path.broad - up);
            side += width;
            ++number;
        }
        float wide   = Math::Minimum(0.9f, path.broad * 0.4f);
        float middle = Jitter(path, 3400, Math::Maximum(half - wide * 0.5f - 0.25f, 0));
        path.Box(path.Chance(3401) < given.lit ? given.dim_glass : given.dark_glass, path.length + 0.05f, path.length + 0.1f, middle, 0.95f, wide, 0.85f);
        for (int edge = -1; edge <= 1; ++edge)
        {
            path.Box(given.boards, path.length + 0.05f, path.length + 0.13f, middle + edge * wide * 0.5f, 0.9f, 0.06f, 0.95f);
        }
        path.Box(given.boards, path.length + 0.05f, path.length + 0.17f, middle, 0.88f, wide + 0.2f, 0.06f);
        path.Box(given.boards, path.length + 0.05f, path.length + 0.4f, middle, 1.82f, wide + 0.3f, 0.04f);
    }

    float ends   = path.length + (path.is_jutting ? 0.3f : 0.0f);
    float at     = 0;
    int   number = 2000;
    float slope  = 0.35f;
    while (at < ends)
    {
        float width = Math::Minimum(0.8f + path.Chance(number) * 0.5f, ends - at);
        float lift  = path.Chance(number + 100) * 0.08f;
        float over  = 0.25f + path.Chance(number + 200) * 0.3f;
        path.Beam(SheetOf(given, path, number + 700), path.Level(at + width * 0.5f, -half - over, path.tall + 0.02f + lift), path.Level(at + width * 0.5f, half + 0.3f, path.tall + slope + lift), width + 0.08f, 0.03f);
        at += width;
        ++number;
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.poles, 0, path.length, edge * half * 0.8f, -0.24f, 0.1f, 0.14f);
        AddStruts(path, given.poles, edge * half * 0.8f, 1.15f + path.Chance(edge + 5000) * 0.35f, 0.09f);
    }
    float tank = path.length * (0.35f + path.Chance(6000) * 0.3f);
    if (path.Chance(6001) < 0.6f && path.length > 1.5f)
    {
        path.Box(given.sheet_2, tank - 0.5f, tank + 0.5f, 0.2f, path.tall + 0.35f, 0.9f, 0.85f);
        path.Box(given.poles, tank - 0.55f, tank + 0.55f, 0.2f, path.tall + 0.7f, 0.95f, 0.05f);
    }
}

void BuildPlankWalk(Part::PlankWalk given, Strand path)
{
    float half   = path.broad * 0.5f;
    int   planks = int(Math::Clamped(Math::Round(path.broad / 0.27f), 2, 12));
    float width  = path.broad / planks;
    for (int plank = 0; plank < planks; ++plank)
    {
        float at     = 0;
        int   number = plank * 40;
        while (at < path.length)
        {
            float length = Math::Minimum(2.2f + path.Chance(number) * 1.6f, path.length - at);
            path.Box(given.boards, Math::Maximum(at - 0.12f, 0), at + length, -half + width * (plank + 0.5f) + Jitter(path, number + 9, 0.015f), -0.05f + (number % 2) * 0.03f + path.Chance(number + 5) * 0.01f, width - 0.02f, 0.04f);
            at += length;
            ++number;
        }
    }
    int   bays = int(Math::Clamped(Math::Round(path.length / 1.9f), 1, 30));
    float bay  = (path.length - 0.4f) / bays;
    for (int index = 0; index <= bays; ++index)
    {
        float at = 0.2f + bay * index;
        path.Box(given.poles, at - 0.03f, at + 0.03f, 0, -0.12f, path.broad + 0.4f, 0.06f);
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.Box(given.poles, at - 0.025f, at + 0.025f, edge * (half + 0.06f), -0.2f, 0.05f, 1.3f + path.Chance(index + 900) * 0.15f);
        }
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.poles, 0, path.length, edge * (half + 0.06f), -0.18f, 0.06f, 0.06f);
        path.Box(given.poles, 0, path.length, edge * (half + 0.1f), 1.0f, 0.045f, 0.045f);
        path.Box(given.poles, 0, path.length, edge * (half + 0.1f), 0.5f, 0.04f, 0.04f);
        AddStruts(path, given.poles, edge * (half + 0.06f), 0.9f, 0.05f);
    }
}

void AddFrame(Strand path, Content::Finish finish, float from, float to, float wide, float tall, float thickness)
{
    path.Box(finish, from, to, 0, -0.02f - thickness, wide + 2 * thickness, thickness);
    path.Box(finish, from, to, 0, tall, wide + 2 * thickness, thickness);
    path.Box(finish, from, to, -(wide + thickness) * 0.5f, -0.02f, thickness, tall + 0.02f);
    path.Box(finish, from, to, (wide + thickness) * 0.5f, -0.02f, thickness, tall + 0.02f);
}

void AddSlant(Strand path, Content::Finish finish, float from, float to, float side, float up, float next_side, float next_up, float thickness)
{
    Vector3 across = path.Level(from, next_side, next_up) - path.Level(from, side, up);
    path.Beam(finish, path.Level(from, (side + next_side) * 0.5f, (up + next_up) * 0.5f), path.Level(to, (side + next_side) * 0.5f, (up + next_up) * 0.5f), thickness, across.length, across);
}

void BuildLightTube(Part::LightTube given, Strand path)
{
    float half = path.broad * 0.5f;
    float cut  = Math::Minimum(path.broad, path.tall) * 0.27f;
    float foot = cut * 0.45f;
    int   ribs = int(Math::Clamped(Math::Round(path.length / given.rib), 2, 48));
    float gap  = path.length / ribs;

    path.Box(given.hull, 0, path.length, 0, -0.3f, path.broad - 2 * foot, 0.3f);
    path.Box(given.hull, 0, path.length, 0, path.tall, path.broad - 2 * cut, 0.2f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        AddSlant(path, given.hull, 0, path.length, edge * (half - foot), -0.02f, edge * half, foot, 0.05f);
        path.Box(given.glass, 0, path.length, edge * half, foot, 0.05f, path.tall - cut - foot);
        AddSlant(path, given.glass, 0, path.length, edge * half, path.tall - cut, edge * (half - cut), path.tall, 0.05f);
        path.Box(given.hull, 0, path.length, edge * half, path.tall * 0.36f, 0.16f, 0.2f, 0.05f);
        path.Box(given.light, 1.2f, path.length - 1.2f, edge * (half - cut + 0.04f), path.tall - 0.07f, 0.07f, 0.05f);
        for (int rib = 1; rib < ribs; ++rib)
        {
            AddSlant(path, given.hull, gap * rib - 0.1f, gap * rib + 0.1f, edge * (half - foot), -0.05f, edge * (half + 0.05f), foot, 0.16f);
            path.Box(given.hull, gap * rib - 0.1f, gap * rib + 0.1f, edge * (half + 0.05f), foot, 0.16f, path.tall - cut - foot);
            AddSlant(path, given.hull, gap * rib - 0.1f, gap * rib + 0.1f, edge * (half + 0.05f), path.tall - cut, edge * (half - cut), path.tall + 0.05f, 0.16f);
        }
        for (int rib = 0; rib < ribs; ++rib)
        {
            float from = gap * rib + 0.24f;
            float to   = gap * (rib + 1) - 0.24f;
            float draw = path.Chance(rib * 4 + edge + 1);
            if (draw < 0.2f)
            {
                continue;
            }
            float ends = draw < 0.55f ? from + (to - from) * 0.45f : to;
            path.Box(given.light, from, ends, edge * (half + 0.05f), path.tall * 0.36f + 0.36f, 0.05f, 0.07f);
            if (draw > 0.7f)
            {
                path.Box(given.light, from, from + 0.07f, edge * (half + 0.05f), path.tall * 0.36f + 0.36f, 0.05f, 0.42f);
            }
        }
    }
    for (int end = 0; end < 2; ++end)
    {
        float wall = end * path.length;
        float into = end == 0 ? 1.0f : -1.0f;
        AddFrame(path, given.hull, Math::Minimum(wall, wall + into * 0.9f), Math::Maximum(wall, wall + into * 0.9f), path.broad - 0.1f, path.tall, 0.4f);
        AddFrame(path, given.light, Math::Minimum(wall + into * 0.9f, wall + into * 0.96f), Math::Maximum(wall + into * 0.9f, wall + into * 0.96f), path.broad - 0.06f, path.tall + 0.03f, 0.26f);
        AddFrame(path, given.hull, Math::Minimum(wall + into * 0.96f, wall + into * 1.2f), Math::Maximum(wall + into * 0.96f, wall + into * 1.2f), path.broad - 0.06f, path.tall, 0.32f);
    }
    path.Place(given.lamp, path.Level(path.length * 0.5f, 0, -0.34f), path.Yaw(0));
}

void AddLouvres(Strand path, Content::Finish paint, Content::Finish hull, float at, float side, float up, float width, float height)
{
    float edge  = side < 0 ? -1.0f : 1.0f;
    int   slats = int(Math::Clamped(height / 0.24f, 3, 40));
    float step  = (height - 0.3f) / slats;
    AddPlate(path, paint, at, side - edge * 0.1f, up, width, height, 0.3f, Math::Minimum(width, height) * 0.16f);
    AddPlate(path, hull, at, side - edge * 0.06f, up + 0.14f, width - 0.28f, height - 0.28f, 0.26f, Math::Minimum(width, height) * 0.13f);
    for (int slat = 0; slat < slats; ++slat)
    {
        bool  narrow = slat == 0 || slat == slats - 1;
        float reach  = width * 0.5f - (narrow ? 0.42f : 0.22f);
        path.Box(paint, at - reach, at + reach, side + edge * 0.07f, up + 0.18f + step * slat, 0.1f, step * 0.8f);
    }
}

void BuildHullBlock(Part::HullBlock given, Strand path)
{
    float half = path.broad * 0.5f;
    int   bays = int(Math::Clamped(Math::Round(path.length / 3.1f), 1, 12));
    float bay  = path.length / bays;
    int   sign = bays == 1 ? -1 : int(path.Chance(1) * bays);
    float room = path.tall - 1.9f;

    path.Box(given.hull, 0, path.length, 0, 0.3f, path.broad - 0.7f, path.tall - 0.6f);
    path.Box(given.hull, 0, path.length, 0, -0.1f, path.broad, 0.85f, 0.3f);
    path.Box(given.hull, 0, path.length, 0, path.tall - 0.8f, path.broad, 0.85f, 0.3f);
    path.Box(given.paint, 0, path.length, 0, path.tall - 0.95f, path.broad - 0.24f, 0.1f);
    path.Box(given.light, 0.3f, path.length - 0.3f, 0, 0.78f, path.broad - 0.52f, 0.06f);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        float side = edge * (half - 0.32f);
        for (int index = 0; index <= bays; ++index)
        {
            path.Box(given.hull, bay * index - 0.22f, bay * index + 0.22f, edge * (half - 0.28f), 0.4f, 0.5f, path.tall - 0.8f, 0.12f);
        }
        for (int index = 0; index < bays; ++index)
        {
            float middle = bay * (index + 0.5f);
            if (index == sign)
            {
                path.Box(given.hull, middle - bay * 0.5f, middle + bay * 0.5f, side, 0.7f, 0.3f, path.tall - 1.5f);
                int number = 1 + int(path.Chance(2) * 98);
                path.Write(given.mark, (number < 10 ? "0" : "") + number, middle, edge * (half - 0.14f), 0.95f + room * 0.5f - Math::Minimum(room * 0.62f, 1.7f) * 0.5f, Math::Minimum(room * 0.62f, 1.7f), 0.06f);
                continue;
            }
            float column = 0.42f;
            float wide   = bay - 0.62f - column;
            float turned = (index + edge) % 2 == 0 ? 1.0f : -1.0f;
            AddLouvres(path, given.paint, given.hull, middle + turned * column * 0.55f, side, 0.95f, wide, room);
            for (int lit = 0; lit < int(room / 0.42f); ++lit)
            {
                float draw = path.Chance(100 + index * 40 + lit + (edge + 1) * 700);
                path.Box(draw < given.lit ? given.window : given.dark_glass, middle - turned * (wide * 0.5f + 0.02f) - 0.13f, middle - turned * (wide * 0.5f + 0.02f) + 0.13f, side + edge * 0.0f, 1.0f + lit * 0.42f, 0.4f, 0.26f);
            }
        }
    }
    if (path.is_jutting)
    {
        AddFront(given, path, room);
    }
    path.Box(given.hull, 0, path.length, 0, -0.42f, path.broad * 0.42f, 0.5f, 0.12f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.duct, 0, path.length - (path.is_jutting ? 0.5f : 0.0f), edge * half * 0.62f, -0.5f, 0.42f, 0.42f, 0.21f);
        for (int index = 0; index < bays; ++index)
        {
            path.Box(given.hull, bay * (index + 0.5f) - 0.09f, bay * (index + 0.5f) + 0.09f, edge * half * 0.62f, -0.56f, 0.54f, 0.54f, 0.12f);
        }
    }
    for (int index = 0; index < bays; ++index)
    {
        path.Box(given.light, bay * index + 0.5f, bay * (index + 1) - 0.5f, 0, -0.45f, 0.1f, 0.05f);
    }
    AddRoofBoxes(path, given.hull, given.dark_glass, given.hull, path.tall + 0.02f, 0.5f);
}

void AddFront(Part::HullBlock given, Strand path, float room)
{
    int   plates = int(Math::Clamped(Math::Round((path.broad - 0.8f) / 2.0f), 1, 6));
    float wide   = (path.broad - 0.8f) / plates;
    path.Box(given.hull, path.length - 0.3f, path.length + 0.02f, 0, 0.3f, path.broad - 0.5f, path.tall - 0.6f, 0.2f);
    for (int plate = 0; plate < plates; ++plate)
    {
        float side = -path.broad * 0.5f + 0.4f + wide * (plate + 0.5f);
        path.Box(given.paint, path.length, path.length + 0.1f, side, 0.95f, wide - 0.24f, room, 0.3f);
        for (int row = 0; row < int((room - 0.4f) / 0.5f); ++row)
        {
            path.Box(path.Chance(900 + plate * 20 + row) < given.lit ? given.window : given.dark_glass, path.length + 0.06f, path.length + 0.14f, side, 1.2f + row * 0.5f, wide - 0.9f, 0.28f);
        }
    }
}

void BuildRedGirder(Part::RedGirder given, Strand path)
{
    float half = path.broad * 0.5f;
    int   ribs = int(Math::Clamped(Math::Round(path.length / 1.3f), 2, 60));
    float gap  = path.length / ribs;

    path.Box(given.hull, 0, path.length, 0, 0.1f, path.broad - 0.56f, path.tall - 0.2f);
    path.Box(given.hull, 0, path.length, 0, path.tall - 0.16f, path.broad, 0.16f);
    path.Box(given.belly, 0, path.length, 0, 0, path.broad, 0.16f, 0.06f);
    for (int rib = 0; rib <= ribs; ++rib)
    {
        path.Box(given.hull, gap * rib - 0.05f, gap * rib + 0.05f, 0, 0.12f, path.broad - 0.1f, path.tall - 0.26f);
        path.Box(given.belly, gap * rib - 0.07f, gap * rib + 0.07f, 0, -0.08f, path.broad - 0.5f, 0.1f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.light, 0.2f, path.length - 0.2f, edge * (half - 0.16f), -0.045f, 0.07f, 0.06f);
        path.Box(given.hull, 0, path.length, edge * (half - 0.05f), path.tall + 0.95f, 0.06f, 0.06f);
        path.Box(given.hull, 0, path.length, edge * (half - 0.05f), path.tall + 0.5f, 0.04f, 0.04f);
        for (int rib = 0; rib <= ribs; ++rib)
        {
            path.Box(given.hull, gap * rib - 0.03f, gap * rib + 0.03f, edge * (half - 0.05f), path.tall, 0.06f, 1.0f);
            if (rib < ribs && rib % 2 == 0)
            {
                path.Box(given.light, gap * (rib + 0.5f) - 0.09f, gap * (rib + 0.5f) + 0.09f, edge * (half - 0.26f), path.tall * 0.5f - 0.05f, 0.08f, 0.1f);
            }
        }
        path.Box(given.pipe, 0, path.length, edge * (half - 0.45f), path.tall + 0.02f, 0.3f, 0.3f, 0.15f);
    }
    for (int cable = 0; cable < given.cables; ++cable)
    {
        float from = path.length * path.Chance(300 + cable) * 0.35f;
        float to   = path.length * (0.65f + path.Chance(320 + cable) * 0.35f);
        AddSlack(path, given.cable, from, to, Jitter(path, 340 + cable, half * 0.8f), -0.02f, (to - from) * (0.05f + path.Chance(360 + cable) * 0.07f), 0.045f);
    }
    for (int end = 0; end < 2; ++end)
    {
        float wall = end * path.length;
        path.Box(given.hull, wall, wall + (end == 0 ? 0.55f : -0.55f), 0, -0.4f, path.broad + 0.4f, path.tall + 0.6f, 0.2f);
    }
}

float CanopyHeight(Strand path, float share)
{
    return path.is_jutting ? path.tall * Math::Power(Math::Maximum(1 - share * share, 0), 0.5) : path.tall * 0.8f * 4 * share * (1 - share);
}

void AddArch(Strand path, Content::Finish finish, float side, float up, float width, float height, float share)
{
    int steps = 12;
    for (int step = 0; step < steps; ++step)
    {
        float from = float(step) / steps;
        float to   = from + share / steps;
        path.Beam(finish, path.Level(path.length * from, side, CanopyHeight(path, from) + up), path.Level(path.length * to, side, CanopyHeight(path, to) + up), width, height);
    }
}

void BuildLitCanopy(Part::LitCanopy given, Strand path)
{
    float half = path.broad * 0.5f;
    int   ribs = int(Math::Clamped(Math::Round(path.broad / given.rib), 1, 24));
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
        path.Box(given.hull, path.length - 0.12f, path.length + 0.2f, 0, -0.55f, path.broad + 0.4f, 0.75f, 0.14f);
        path.Box(given.paint, path.length + 0.1f, path.length + 0.24f, 0, -0.42f, path.broad + 0.1f, 0.5f, 0.1f);
        path.Box(given.light, path.length - 0.05f, path.length + 0.02f, 0, -0.6f, path.broad - 0.2f, 0.06f);
    }
    path.Place(given.lamp, path.Level(path.length * 0.5f, 0, CanopyHeight(path, 0.5f) - 0.1f), path.Yaw(0));
}

void BuildNewsBridge(Part::NewsBridge given, Strand path)
{
    float half   = path.broad * 0.5f;
    float low    = (path.tall - given.band) * 0.5f;
    float free   = path.length - 1.4f;
    int   boards = int(Math::Clamped(Math::Round(free / 40), 1, 4));
    float wide   = free / boards;
    Vector3 side = path.Level(0, 1) - path.Level(0);

    path.Box(given.frame, 0, path.length, 0, -0.3f, path.broad + 0.4f, 0.3f);
    path.Box(given.frame, 0, path.length, 0, path.tall, path.broad + 0.4f, 0.24f);
    path.Box(given.light, 0.5f, path.length - 0.5f, 0, -0.35f, path.broad * 0.5f, 0.07f);
    path.Box(given.light, 1, path.length - 1, 0, path.tall - 0.05f, 0.12f, 0.05f);
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.frame, 0, path.length, edge * (half + 0.08f), 0, 0.16f, low);
        path.Box(given.frame, 0, path.length, edge * (half + 0.08f), path.tall - low, 0.16f, low);
        path.Box(given.hull, 0, path.length, edge * (half + 0.03f), low, 0.06f, given.band);
        for (int board = 0; board < boards; ++board)
        {
            float middle = 0.7f + wide * (board + 0.5f);
            path.Beam(given.words, path.Level(middle, edge * (half + 0.09f), low + given.band), path.Level(middle, edge * (half + 0.09f), low), wide - 0.3f, 0.06f, side);
        }
        for (int post = 0; post <= boards; ++post)
        {
            path.Box(given.frame, 0.7f + wide * post - 0.15f, 0.7f + wide * post + 0.15f, edge * (half + 0.1f), 0, 0.2f, path.tall, 0.04f);
        }
    }
    for (int end = 0; end < 2; ++end)
    {
        AddFrame(path, given.hull, end == 0 ? 0.0f : path.length - 0.75f, end == 0 ? 0.75f : path.length, path.broad - 0.06f, path.tall, 0.45f);
    }
    int arms = int(Math::Clamped(path.length / 3.2f, 1, 16));
    for (int arm = 0; arm < arms; ++arm)
    {
        float at = path.length * (arm + 0.5f) / arms;
        for (int edge = -1; edge <= 1; edge += 2)
        {
            path.Beam(given.hull, path.Level(at, edge * half * 0.5f, path.tall + 0.2f), path.Level(at, edge * (half + 0.75f), path.tall + 0.55f), 0.07f, 0.07f);
            path.Box(given.hull, at - 0.28f, at + 0.28f, edge * (half + 0.75f), path.tall + 0.42f, 0.24f, 0.2f, 0.05f);
            path.Box(given.light, at - 0.22f, at + 0.22f, edge * (half + 0.72f), path.tall + 0.4f, 0.14f, 0.03f);
        }
    }
    path.Place(given.lamp, path.Level(path.length * 0.5f, 0, -0.42f), path.Yaw(0));
}

void BuildPowerTrunk(Part::PowerTrunk given, Strand path)
{
    int   ducts = int(Math::Clamped(path.broad / 1.25f, 1, 5));
    float size  = Math::Minimum(path.broad / ducts * 0.9f, path.tall * 0.62f);
    int   rings = int(Math::Clamped(Math::Round(path.length / 2.2f), 2, 40));
    float gap   = path.length / rings;

    for (int duct = 0; duct < ducts; ++duct)
    {
        float side = path.broad * ((duct + 0.5f) / ducts - 0.5f);
        path.Box(duct % 2 == 0 ? given.duct : given.paint, 0, path.length, side, 0.1f, size, size, size * 0.5f);
        for (int ring = 0; ring <= rings; ++ring)
        {
            path.Box(given.hull, gap * ring - 0.09f, gap * ring + 0.09f, side, 0.02f, size + 0.16f, size + 0.16f, (size + 0.16f) * 0.5f);
            if (ring == rings || (path.Chance(ring * 7 + duct) > given.lit))
            {
                continue;
            }
            for (int dash = 0; dash < 5; ++dash)
            {
                float at = gap * (ring + 0.22f + dash * 0.14f);
                for (int edge = -1; edge <= 1; edge += 2)
                {
                    path.Beam(given.light, path.Level(at, side + edge * size * 0.36f, 0.1f + size * 0.14f), path.Level(at + gap * 0.07f, side + edge * size * 0.36f, 0.1f + size * 0.14f), 0.1f, 0.06f, path.Level(at, edge, -1) - path.Level(at));
                }
            }
        }
    }
    for (int ring = 0; ring <= rings; ring += 2)
    {
        path.Box(given.hull, gap * ring - 0.16f, gap * ring + 0.16f, 0, -0.22f, path.broad + 0.3f, 0.3f, 0.06f);
    }
    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Box(given.hull, 0, path.length, edge * path.broad * 0.36f, -0.3f, 0.18f, 0.24f);
    }
    float top  = 0.1f + size;
    int   sets = int(Math::Clamped(path.length / 7, 1, 5));
    for (int index = 0; index < sets; ++index)
    {
        float middle = path.length * (index + 0.5f) / sets;
        path.Box(given.hull, middle - 1.1f, middle + 1.1f, 0, top - 0.12f, path.broad * 0.72f, 0.55f, 0.12f);
        for (int fin = 0; fin < 9; ++fin)
        {
            path.Box(given.hull, middle - 1.0f + fin * 0.25f - 0.03f, middle - 1.0f + fin * 0.25f + 0.03f, 0, top - 0.05f, path.broad * 0.72f + 0.3f, 0.4f);
        }
        for (int coil = -1; coil <= 1; ++coil)
        {
            Vector3 foot = path.Level(middle + coil * 0.7f, 0, top + 0.4f);
            for (int disc = 0; disc < 5; ++disc)
            {
                float wide = disc % 2 == 0 ? 0.42f : 0.26f;
                path.Beam(disc == 3 ? given.arc : given.hull, foot + Vector3(0, disc * 0.14f, 0), foot + Vector3(0, disc * 0.14f + 0.14f, 0), wide, wide, path.Level(0, 1) - path.Level(0), wide * 0.5f);
            }
            AddSlack(path, given.cable, middle + coil * 0.7f, coil <= 0 ? 0.0f : path.length, coil * path.broad * 0.2f, top + 1.08f, 0.35f, 0.05f);
        }
    }
}
