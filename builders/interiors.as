const float rim_width = 0.16f;

void BuildInterior(Part::Interior given, Room here)
{
    FrameRoom(given, here);
    if (given.style == "ribbed")
    {
        BuildRibbed(given, here);
    }
    else if (given.style == "crystal")
    {
        BuildCrystal(given, here);
    }
    else if (given.style == "hive")
    {
        BuildHive(given, here);
    }
    else if (given.style == "stripes")
    {
        BuildStripes(given, here);
    }
    else if (given.style == "stepped")
    {
        BuildStepped(given, here);
    }
    else
    {
        BuildFaceted(given, here);
    }
}

float Least(float left, float right)
{
    return left < right ? left : right;
}

float Most(float left, float right)
{
    return left > right ? left : right;
}

float Widened(Room here)
{
    float size = Math::Sqrt(here.width * here.depth / 140);
    return size < 1 ? 1 : size > 2.4f ? 2.4f : size;
}

int PartsOf(float length, float every)
{
    int parts = int(length / every + 0.5f);
    return parts < 1 ? 1 : parts;
}

float FootOfSlant(Part::Interior given, Room here)
{
    return Most(2.36f, here.height - given.slant);
}

float SpanOf(Room here, RoomSide wall)
{
    return wall.is_long ? here.width : here.depth;
}

float AlongAt(Room here, RoomSide wall, float at)
{
    return wall.Along(wall.is_long ? here.Ceiling().Position(at, 0) : here.Ceiling().Position(0, at));
}

void HangLamps(Part::Interior given, Room here, float ahead, float turn = 0)
{
    RoomSide ceiling = here.Ceiling();
    int      across  = PartsOf(here.width, 4.2f * Widened(here));
    int      deep    = PartsOf(here.depth, 4.2f * Widened(here));
    for (int column = 0; column < across && column < 7; ++column)
    {
        for (int row = 0; row < deep && row < 7; ++row)
        {
            float along = here.width * (column + 0.5f) / across;
            float up    = here.depth * (row + 0.5f) / deep;
            if (ceiling.IsFree(along - 0.2f, up - 0.2f, 0.4f, 0.4f))
            {
                ceiling.Place(given.lamp, along, up, ahead, turn);
            }
        }
    }
}

void FrameRoom(Part::Interior given, Room here)
{
    for (int index = 0; index < here.wall_count; ++index)
    {
        RoomSide wall = here.Wall(index);
        for (int opening = 0; opening < wall.opening_count; ++opening)
        {
            FrameOpening(given, wall, wall.OpeningFrom(opening), wall.OpeningTo(opening), wall.OpeningLow(opening), wall.OpeningHigh(opening));
        }
    }
}

void FrameOpening(Part::Interior given, RoomSide wall, float left, float right, float low, float high)
{
    Outline rim = wall.Outline();
    if (low > 0.1f)
    {
        rim.Box(left - 0.1f, low - 0.1f, right - left + 0.2f, high - low + 0.2f, 0.09f);
        rim.Frame(given.trim, 0.13f, 0.11f, 0.035f);
        return;
    }
    float half = rim_width * 0.5f;
    if (given.style == "stepped" && high + 0.5f < wall.height)
    {
        rim.Add(left - rim_width, 0);
        rim.Add(right + rim_width, 0);
        rim.Add(right + rim_width, high - 0.1f);
        rim.Add(right + 0.02f, high - 0.1f);
        rim.Add(right + 0.02f, high + 0.12f);
        rim.Add(right - 0.18f, high + 0.12f);
        rim.Add(right - 0.18f, high + 0.28f);
        rim.Add(right - 0.36f, high + 0.28f);
        rim.Add(right - 0.36f, high + 0.44f);
        rim.Add(left + 0.36f, high + 0.44f);
        rim.Add(left + 0.36f, high + 0.28f);
        rim.Add(left + 0.18f, high + 0.28f);
        rim.Add(left + 0.18f, high + 0.12f);
        rim.Add(left - 0.02f, high + 0.12f);
        rim.Add(left - 0.02f, high - 0.1f);
        rim.Add(left - rim_width, high - 0.1f);
        rim.Fill(given.trim, 0.12f, 0.02f);
        rim.Clear();
        rim.Box((left + right) * 0.5f - 0.14f, high + 0.2f, 0.28f, 0.05f);
        rim.Fill(given.light, 0.012f, 0, 0.12f);
        return;
    }
    rim.Add(left - half, 0);
    rim.Add(left - half, high - 0.22f);
    rim.Add(left + 0.22f, high + half);
    rim.Add(right - 0.22f, high + half);
    rim.Add(right + half, high - 0.22f);
    rim.Add(right + half, 0);
    rim.Line(given.trim, rim_width, 0.12f, 0.035f);
    if (high + 0.05f < wall.height)
    {
        rim.Clear();
        rim.Add(left + 0.3f, high + half);
        rim.Add(right - 0.3f, high + half);
        rim.Line(given.light, 0.025f, 0.012f, 0, 0.12f);
    }
}

void AddFoot(Part::Interior given, Room here)
{
    Band foot = here.Band(given.trim);
    foot.Add(0.09f, 0);
    foot.Add(0.09f, 0.09f);
    foot.Add(0.03f, 0.17f);
    foot.Add(0, 0.17f);
    foot.Run();
}

void AddCrown(Part::Interior given, Room here, Content::Finish slope)
{
    float low   = FootOfSlant(given, here);
    float reach = here.height - low;
    Band  crown = here.Band(given.trim);
    crown.Add(0, low);
    crown.Add(0.08f, low);
    crown.Add(0.08f, low + 0.05f);
    crown.finish = given.light;
    crown.Add(0.1f, low + 0.08f);
    crown.finish = given.trim;
    crown.Add(0.14f, low + 0.08f);
    crown.finish = slope;
    crown.Add(reach, here.height - 0.06f);
    crown.finish = given.trim;
    crown.Add(reach + 0.06f, here.height);
    crown.Run();
}

bool HasOwnFloor(Room here)
{
    return !(here.floor_finish == here.record.floor);
}

void AddFloorField(Part::Interior given, Room here, float border, float cut)
{
    if (HasOwnFloor(here) || here.width < 2 * border + 0.4f || here.depth < 2 * border + 0.4f)
    {
        return;
    }
    Outline field = here.Floor().Outline();
    field.Box(border, border, here.width - 2 * border, here.depth - 2 * border, cut);
    field.Fill(given.gloss, 0.003f);
    field.Frame(given.inlay, 0.035f, 0.006f);
    field.Clear();
    field.Box(border + 0.1f, border + 0.1f, here.width - 2 * border - 0.2f, here.depth - 2 * border - 0.2f, cut);
    field.Frame(given.line, 0.012f, 0.006f);
}

void AddRib(Part::Interior given, Room here, RoomSide wall, float along, float top)
{
    float reach = here.height - top;
    float width = 0.2f;
    if (wall.HasStairs(along - width, along + width) || wall.HasThing(along - width, along + width) || !wall.IsFree(along - width, 0.05f, 2 * width, top - 0.05f))
    {
        return;
    }
    Band rib = wall.Band(given.trim);
    rib.Add(0.24f, 0);
    rib.Add(0.24f, 0.3f);
    rib.Add(0.12f, 0.62f);
    rib.Add(0.12f, top - 0.18f);
    rib.Add(0.24f, top + 0.02f);
    rib.Add(reach + 0.3f, here.height - 0.1f);
    rib.Add(reach + 0.3f, here.height);
    rib.Run(along - width * 0.5f, along + width * 0.5f);
    Outline seam = wall.Outline();
    seam.Add(along, 0.7f);
    seam.Add(along, top - 0.24f);
    seam.Line(given.line, 0.03f, 0.006f, 0, 0.12f);
}

bool ShowsThing(RoomSide wall, float left, float right, float low, float high)
{
    return wall.HasThing(left, right, low, high) && !wall.HasThing(left, right, 0, 0.25f);
}

void AddSmoothPlate(RoomSide wall, Content::Finish finish, float left, float right, float foot, float top)
{
    wall.Box(finish, left, foot, right - left, top - foot, 0.07f, 0, 0.05f);
}

void AddWallLight(Part::Interior given, RoomSide wall, float along, float up, float side)
{
    if (wall.HasThing(along - 0.2f, along + 0.2f, up - 0.4f, up + 0.4f))
    {
        return;
    }
    Outline shade = wall.Outline();
    shade.Add(along - 0.16f * side, up - 0.34f);
    shade.Add(along + 0.05f * side, up - 0.34f);
    shade.Add(along + 0.16f * side, up - 0.18f);
    shade.Add(along + 0.16f * side, up + 0.34f);
    shade.Add(along - 0.05f * side, up + 0.34f);
    shade.Add(along - 0.16f * side, up + 0.18f);
    shade.Fill(given.trim, 0.09f, 0.03f, 0.07f);
    shade.Clear();
    shade.Add(along - 0.05f * side, up - 0.24f);
    shade.Add(along + 0.05f * side, up - 0.12f);
    shade.Add(along + 0.05f * side, up + 0.24f);
    shade.Add(along - 0.05f * side, up + 0.12f);
    shade.Fill(given.cool, 0.012f, 0, 0.16f);
    wall.Place(given.corner, along, up, 0.6f);
}

void AddCornerSteps(Outline shape, float along, float up, float side, float size, int steps)
{
    for (int count = 0; count < steps; ++count)
    {
        int step = side < 0 ? count : steps - 1 - count;
        if (side < 0)
        {
            shape.Add(along + side * step * size, up - (steps - step) * size);
            shape.Add(along + side * (step + 1) * size, up - (steps - step) * size);
        }
        else
        {
            shape.Add(along + side * (step + 1) * size, up - (steps - 1 - step) * size);
            shape.Add(along + side * (step + 1) * size, up - (steps - step) * size);
        }
    }
    shape.Add(side < 0 ? along + side * steps * size : along, side < 0 ? up : up - steps * size);
}

int AccentWall(Room here)
{
    int   best   = -1;
    float widest = 0;
    for (int index = 0; index < here.wall_count; ++index)
    {
        RoomSide wall = here.Wall(index);
        if (wall.opening_count == 0 && wall.width > widest + 0.01f)
        {
            best   = index;
            widest = wall.width;
        }
    }
    return best;
}

void BuildFaceted(Part::Interior given, Room here)
{
    int accent = AccentWall(here);
    AddFoot(given, here);
    AddCrown(given, here, given.second);
    for (int index = 0; index < here.wall_count; ++index)
    {
        DressFacetedWall(given, here, here.Wall(index), index, index == accent);
    }
    DressFacetedCeiling(given, here);
    HangLamps(given, here, 0.13f, 90);
    AddFloorField(given, here, 0.42f, here.depth * 0.22f);
    AddFloorChevrons(given, here);
}

void AddFloorChevrons(Part::Interior given, Room here)
{
    if (HasOwnFloor(here))
    {
        return;
    }
    Outline line = here.Floor().Outline();
    float   half = here.depth * 0.5f - 0.46f;
    float   cut  = here.depth * 0.22f;
    int     bays = PartsOf(here.width, given.every * Widened(here));
    for (int bay = 1; bay < bays; ++bay)
    {
        float middle = here.width * bay / bays;
        if (middle < 0.46f + cut || middle + half * 0.3f > here.width - 0.46f)
        {
            continue;
        }
        line.Clear();
        line.Add(middle, 0.46f);
        line.Add(middle, 0.46f + half * 0.55f);
        line.Add(middle + half * 0.3f, 0.46f + half);
        line.Add(middle, 0.46f + half * 1.45f);
        line.Add(middle, 0.46f + half * 2);
        line.Line(given.trim, 0.03f, 0.005f);
    }
}

void DressFacetedWall(Part::Interior given, Room here, RoomSide wall, int index, bool is_accent)
{
    float span = SpanOf(here, wall);
    int   bays = PartsOf(span, given.every * Widened(here));
    float top  = FootOfSlant(given, here);
    for (int bay = 0; bay < bays; ++bay)
    {
        float start = AlongAt(here, wall, span * bay / bays);
        float end   = AlongAt(here, wall, span * (bay + 1) / bays);
        float left  = Least(start, end);
        float right = Most(start, end);
        float from  = Most(0.09f, left + 0.1f);
        float to    = Least(wall.width - 0.09f, right - 0.1f);
        bool  turns = (bay + index) % 2 == 1;
        if (to - from < 0.3f)
        {
            continue;
        }
        if (right < wall.width - 0.3f && right > 0.3f)
        {
            AddRib(given, here, wall, right, top);
        }
        float piece = from;
        for (int opening = 0; opening < wall.opening_count; ++opening)
        {
            float before = wall.OpeningFrom(opening) - rim_width;
            float after  = wall.OpeningTo(opening) + rim_width;
            if (after < from || before > to)
            {
                continue;
            }
            AddFacetedPlate(given, wall, piece, before, top, turns, false);
            piece = after;
        }
        AddFacetedPlate(given, wall, piece, to, top, turns, is_accent && bay == bays / 2);
    }
}

void AddFacetedPlate(Part::Interior given, RoomSide wall, float left, float right, float top, bool turned, bool is_accent)
{
    float foot   = 0.22f;
    float seam   = 0.045f;
    float middle = (left + right) * 0.5f;
    float low    = 0.78f;
    float high   = 1.28f;
    float run    = (high - low) * 0.5f;
    float from   = turned ? high : low;
    float to     = turned ? low : high;
    float width  = right - left;
    float cut    = 0.32f;
    if (width < 0.35f || !wall.IsFree(left, foot, width, top - foot))
    {
        return;
    }
    if (width < 1.1f)
    {
        wall.Box(given.panel, left + seam, foot, width - 2 * seam, top - foot - seam, 0.05f, 0.12f, 0.03f);
        return;
    }
    if (ShowsThing(wall, left, right, low, high + 0.06f))
    {
        AddSmoothPlate(wall, given.panel, left + seam, right - seam, foot, top - seam);
        return;
    }
    Outline plate = wall.Outline();
    plate.Add(left + seam, foot);
    plate.Add(right - seam, foot);
    plate.Add(right - seam, to - seam);
    plate.Add(middle + run, to - seam);
    plate.Add(middle - run, from - seam);
    plate.Add(left + seam, from - seam);
    plate.Fill(given.second, 0.05f, 0.03f);

    plate.Clear();
    plate.Add(left + seam, from + seam);
    plate.Add(middle - run, from + seam);
    plate.Add(middle + run, to + seam);
    plate.Add(right - seam, to + seam);
    if (turned)
    {
        plate.Add(right - seam, top - seam - cut);
        plate.Add(right - seam - cut, top - seam);
        plate.Add(left + seam, top - seam);
    }
    else
    {
        plate.Add(right - seam, top - seam);
        plate.Add(left + seam + cut, top - seam);
        plate.Add(left + seam, top - seam - cut);
    }
    if (is_accent)
    {
        plate.Clear();
        plate.Add(left + seam, from + seam);
        plate.Add(middle - run, from + seam);
        plate.Add(middle + run, to + seam);
        plate.Add(right - seam, to + seam);
        AddCornerSteps(plate, right - seam, top - seam, -1, 0.17f, 3);
        AddCornerSteps(plate, left + seam, top - seam, 1, 0.17f, 3);
    }
    plate.Fill(is_accent ? given.accent : given.panel, 0.07f, 0.045f);

    plate.Clear();
    plate.Add(left, from);
    plate.Add(middle - run, from);
    plate.Add(middle + run, to);
    plate.Add(right, to);
    plate.Line(given.light, 0.028f, 0.03f);

    if (!is_accent && width > 1.4f && wall.Chance(int(left * 10)) < 0.35f)
    {
        AddWallLight(given, wall, turned ? left + width * 0.27f : right - width * 0.27f, (1.28f + top) * 0.5f + 0.1f, turned ? -1 : 1);
    }
}

void AddTray(Outline tray, float along, float up, float half, float deep, float point)
{
    tray.Clear();
    tray.Add(along - half, up - deep + point);
    tray.Add(along - half + point, up - deep);
    tray.Add(along + half, up - deep);
    tray.Add(along + half, up + deep - point);
    tray.Add(along + half - point, up + deep);
    tray.Add(along - half, up + deep);
}

void DressFacetedCeiling(Part::Interior given, Room here)
{
    RoomSide ceiling = here.Ceiling();
    int      bays    = PartsOf(here.width, given.every * Widened(here));
    int      rows    = PartsOf(here.depth, 5.5f * Widened(here));
    float    inset   = here.height - FootOfSlant(given, here) + 0.06f;
    float    deep    = (here.depth - 2 * inset) / rows * 0.5f - 0.2f;
    float    half    = here.width / bays * 0.5f - 0.3f;
    float    point   = Least(deep * 0.45f, half * 0.8f);
    for (int bay = 1; bay < bays; ++bay)
    {
        ceiling.Box(given.trim, here.width * bay / bays - 0.1f, inset, 0.2f, here.depth - 2 * inset, 0.1f);
    }
    if (half < 0.3f || deep < 0.3f)
    {
        return;
    }
    Outline tray = ceiling.Outline();
    for (int bay = 0; bay < bays; ++bay)
    {
        for (int row = 0; row < rows; ++row)
        {
            float along = here.width * (bay + 0.5f) / bays;
            float up    = inset + (here.depth - 2 * inset) * (row + 0.5f) / rows;
            if (!ceiling.IsFree(along - half, up - deep, 2 * half, 2 * deep))
            {
                continue;
            }
            AddTray(tray, along, up, half, deep, point);
            tray.Fill(given.trim, 0.06f, 0.05f);
            AddTray(tray, along, up, half * 0.62f, deep * 0.78f, point * 0.62f);
            tray.Fill(given.second, 0.05f, 0.05f, 0.06f);
            AddTray(tray, along, up, half * 0.4f, deep * 0.68f, point * 0.4f);
            tray.Frame(given.glow, 0.07f, 0.012f, 0, 0.11f);
        }
    }
}

void BuildRibbed(Part::Interior given, Room here)
{
    float low    = Most(2.2f, here.height - Least(0.8f, here.depth * 0.24f));
    float reach  = here.height - low;
    float bench  = Least(0.3f, here.depth * 0.08f);
    Band  plinth = here.Band(given.trim);
    plinth.Add(bench, 0);
    plinth.Add(bench, 0.1f);
    plinth.finish = given.second;
    plinth.Add(0.05f, 0.1f + bench * 1.3f);
    plinth.finish = given.light;
    plinth.Add(0.04f, 0.14f + bench * 1.3f);
    plinth.finish = given.trim;
    plinth.Add(0, 0.14f + bench * 1.3f);
    plinth.Run();
    Band vault = here.Band(given.trim);
    vault.Add(0, low);
    vault.Add(0.06f, low);
    vault.finish = given.cool;
    vault.Add(0.08f, low + 0.04f);
    vault.finish = given.panel;
    vault.Add(reach, here.height - 0.04f);
    vault.finish = given.trim;
    vault.Add(reach + 0.05f, here.height);
    vault.Run();
    for (int index = 0; index < here.wall_count; ++index)
    {
        DressRibbedWall(given, here, here.Wall(index), low, bench);
    }
    DressRibbedCeiling(given, here, reach);
    HangLamps(given, here, 0.2f);
    AddFloorField(given, here, bench + 0.22f, 0.3f);
}

void DressRibbedWall(Part::Interior given, Room here, RoomSide wall, float low, float bench)
{
    float span  = SpanOf(here, wall);
    float every = given.every * 0.6f * Widened(here);
    int   bays  = PartsOf(span, every);
    float reach = here.height - low;
    float foot  = 0.2f + bench * 1.3f;
    float size  = (low - foot - 0.06f) / 3;
    for (int bay = 0; bay < bays; ++bay)
    {
        float start = AlongAt(here, wall, span * bay / bays);
        float end   = AlongAt(here, wall, span * (bay + 1) / bays);
        float left  = Least(start, end) + 0.11f;
        float right = Most(start, end) - 0.11f;
        if (right + 0.11f < wall.width - 0.25f && right > 0.2f && !wall.HasStairs(right, right + 0.22f) && !wall.HasThing(right, right + 0.22f) && wall.IsFree(right, 0.05f, 0.22f, low))
        {
            Band rib = wall.Band(given.trim);
            rib.Add(bench + 0.12f, 0);
            rib.Add(bench + 0.12f, 0.16f);
            rib.Add(0.15f, 0.2f + bench * 1.3f);
            rib.Add(0.15f, low - 0.06f);
            rib.Add(reach + 0.16f, here.height - 0.09f);
            rib.Add(reach + 0.16f, here.height);
            rib.Run(right + 0.02f, right + 0.2f);
        }
        left  = Most(left, 0.12f);
        right = Least(right, wall.width - 0.12f);
        if (right - left < 0.2f || !wall.IsFree(left, foot, right - left, low - foot))
        {
            continue;
        }
        if (ShowsThing(wall, left, right, 1.3f, low))
        {
            bool joins = left > 0.3f && ShowsThing(wall, left - 0.22f, left, 1.3f, low) && wall.IsFree(left - 0.4f, foot, 0.4f, low - foot);
            while (right + 0.4f < wall.width && ShowsThing(wall, right, right + 0.22f, 1.3f, low) && wall.IsFree(right, foot, 0.4f, low - foot))
            {
                right = Least(right + span / bays, wall.width - 0.12f);
            }
            if (!joins && wall.IsFree(left, foot, right - left, low - foot))
            {
                AddSmoothPlate(wall, given.second, left, right, foot + 0.02f, low - 0.08f);
            }
            continue;
        }
        for (int slat = 0; slat < 3; ++slat)
        {
            bool is_marked = slat == 1 && wall.Chance(bay) < 0.2f;
            wall.Box(is_marked ? given.accent : slat == 1 ? given.panel : given.second, left, foot + size * slat + 0.02f, right - left, size - 0.04f, 0.07f, 0, 0.05f);
        }
    }
}

void DressRibbedCeiling(Part::Interior given, Room here, float reach)
{
    RoomSide ceiling = here.Ceiling();
    int      bays    = PartsOf(here.width, given.every * 0.6f * Widened(here));
    int      rows    = PartsOf(here.depth, 4.2f * Widened(here));
    float    clear   = here.depth - 2 * reach - 0.1f;
    float    size    = here.width / bays;
    if (clear < 0.3f)
    {
        return;
    }
    Outline spine = ceiling.Outline();
    for (int bay = 0; bay < bays; ++bay)
    {
        float along = size * bay;
        if (bay > 0)
        {
            ceiling.Box(given.trim, along - 0.09f, reach, 0.18f, here.depth - 2 * reach, 0.09f);
        }
        for (int row = 0; row < rows; ++row)
        {
            float up   = reach + 0.05f + clear * (row + 0.5f) / rows;
            float half = Least(0.42f, clear / rows * 0.32f);
            float from = along + (bay == 0 ? Most(reach, 0.16f) + 0.1f : 0.16f);
            float to   = along + size - (bay == bays - 1 ? Most(reach, 0.16f) + 0.1f : 0.16f);
            if (to - from < 0.3f)
            {
                continue;
            }
            spine.Clear();
            spine.Box(from, up - half, to - from, half * 2, half * 0.5f);
            spine.Fill(given.trim, 0.06f, 0.03f);
            spine.Clear();
            spine.Box(from + 0.1f, up - half * 0.45f, to - from - 0.2f, half * 0.9f, half * 0.3f);
            spine.Fill(given.glow, 0.012f, 0, 0.06f);
        }
    }
}

void BuildCrystal(Part::Interior given, Room here)
{
    AddFoot(given, here);
    AddCrown(given, here, given.trim);
    float top = FootOfSlant(given, here) - 0.05f;
    for (int index = 0; index < here.wall_count; ++index)
    {
        RoomSide wall  = here.Wall(index);
        int      bays  = PartsOf(wall.width - 0.2f, given.every * 0.8f * Widened(here));
        float    size  = (wall.width - 0.2f) / bays;
        float    waist = 0.24f + (top - 0.24f) * 0.42f;
        for (int bay = 0; bay < bays; ++bay)
        {
            float left   = 0.1f + size * bay;
            float right  = left + size;
            float middle = left + size * (0.35f + 0.3f * wall.Chance(bay));
            if (ShowsThing(wall, left, right, 1.0f, top) && wall.IsFree(left, 0.24f, size, top - 0.24f))
            {
                AddSmoothPlate(wall, given.panel, left + 0.04f, right - 0.04f, 0.26f, top - 0.02f);
                continue;
            }
            AddShard(given, wall, left, 0.24f, right, 0.24f, middle, waist, bay * 6);
            AddShard(given, wall, left, 0.24f, middle, waist, left, top, bay * 6 + 1);
            AddShard(given, wall, right, 0.24f, right, top, middle, waist, bay * 6 + 2);
            AddShard(given, wall, middle, waist, right, top, left, top, bay * 6 + 3);
        }
    }
    DressCrystalCeiling(given, here);
    HangLamps(given, here, 0.25f);
    AddFloorShards(given, here);
}

void AddShard(Part::Interior given, RoomSide side, float first_along, float first_up, float second_along, float second_up, float third_along, float third_up, int number)
{
    float   chance = side.Chance(number);
    float   along  = (first_along + second_along + third_along) / 3;
    float   up     = (first_up + second_up + third_up) / 3;
    float   kept   = 0.94f;
    Outline shard  = side.Outline();
    shard.Add(along + (first_along - along) * kept, up + (first_up - up) * kept);
    shard.Add(along + (second_along - along) * kept, up + (second_up - up) * kept);
    shard.Add(along + (third_along - along) * kept, up + (third_up - up) * kept);
    shard.Fill(chance < 0.12f ? given.accent : chance < 0.4f ? given.second : chance < 0.8f ? given.panel : given.trim, 0.05f + 0.1f * side.Chance(number + 1000), 0.12f + 0.16f * side.Chance(number + 2000));
    if (side.Chance(number + 3000) < 0.3f)
    {
        shard.Clear();
        shard.Add(first_along, first_up);
        shard.Add(second_along, second_up);
        shard.Add(third_along, third_up);
        shard.Line(side.Chance(number + 4000) < 0.5f ? given.light : given.cool, 0.03f, 0.02f);
    }
}

void DressCrystalCeiling(Part::Interior given, Room here)
{
    RoomSide ceiling = here.Ceiling();
    float    inset   = here.height - FootOfSlant(given, here) + 0.1f;
    float    width   = here.width - 2 * inset;
    float    depth   = here.depth - 2 * inset;
    int      across  = PartsOf(width, given.every * 0.8f * Widened(here));
    int      rows    = PartsOf(depth, given.every * 0.8f * Widened(here));
    if (width < 0.5f || depth < 0.5f)
    {
        return;
    }
    for (int column = 0; column < across; ++column)
    {
        for (int row = 0; row < rows; ++row)
        {
            float left   = inset + width * column / across;
            float right  = inset + width * (column + 1) / across;
            float near   = inset + depth * row / rows;
            float far    = inset + depth * (row + 1) / rows;
            int   number = column * 64 + row * 4;
            if ((column + row) % 2 == 0)
            {
                AddShard(given, ceiling, left, near, right, near, right, far, number);
                AddCeilingLight(given, ceiling, left, near, right, far, left, far, number + 1);
            }
            else
            {
                AddShard(given, ceiling, left, near, right, near, left, far, number);
                AddCeilingLight(given, ceiling, right, near, right, far, left, far, number + 1);
            }
        }
    }
}

void AddCeilingLight(Part::Interior given, RoomSide ceiling, float first_along, float first_up, float second_along, float second_up, float third_along, float third_up, int number)
{
    if (ceiling.Chance(number) > 0.45f)
    {
        AddShard(given, ceiling, first_along, first_up, second_along, second_up, third_along, third_up, number);
        return;
    }
    float   along = (first_along + second_along + third_along) / 3;
    float   up    = (first_up + second_up + third_up) / 3;
    Outline light = ceiling.Outline();
    light.Add(along + (first_along - along) * 0.92f, up + (first_up - up) * 0.92f);
    light.Add(along + (second_along - along) * 0.92f, up + (second_up - up) * 0.92f);
    light.Add(along + (third_along - along) * 0.92f, up + (third_up - up) * 0.92f);
    light.Frame(given.trim, 0.09f, 0.1f, 0.04f);
    light.Clear();
    light.Add(along + (first_along - along) * 0.62f, up + (first_up - up) * 0.62f);
    light.Add(along + (second_along - along) * 0.62f, up + (second_up - up) * 0.62f);
    light.Add(along + (third_along - along) * 0.62f, up + (third_up - up) * 0.62f);
    light.Fill(given.glow, 0.02f);
}

void AddFloorShards(Part::Interior given, Room here)
{
    if (HasOwnFloor(here))
    {
        return;
    }
    Outline line   = here.Floor().Outline();
    float   border = 0.3f;
    int     across = PartsOf(here.width - 2 * border, given.every * 1.3f * Widened(here));
    float   size   = (here.width - 2 * border) / across;
    line.Box(border, border, here.width - 2 * border, here.depth - 2 * border);
    line.Fill(given.gloss, 0.003f);
    for (int column = 0; column < across; ++column)
    {
        float left  = border + size * column;
        float lean  = size * (0.3f + 0.4f * here.Chance(column));
        line.Clear();
        line.Add(left, border);
        line.Add(left + lean, here.depth - border);
        line.Add(left + size, border);
        line.Line(here.Chance(column + 50) < 0.3f ? given.inlay : given.trim, 0.03f, 0.006f);
    }
    line.Clear();
    line.Box(border, border, here.width - 2 * border, here.depth - 2 * border);
    line.Frame(given.inlay, 0.035f, 0.006f);
}

void BuildHive(Part::Interior given, Room here)
{
    AddFoot(given, here);
    float top   = here.height - 0.34f;
    Band  crown = here.Band(given.trim);
    crown.Add(0, top);
    crown.Add(0.12f, top);
    crown.finish = given.light;
    crown.Add(0.12f, top + 0.05f);
    crown.finish = given.trim;
    crown.Add(0.24f, here.height - 0.12f);
    crown.Add(0.24f, here.height);
    crown.Run();
    int accent = AccentWall(here);
    for (int index = 0; index < here.wall_count; ++index)
    {
        DressHiveWall(given, here, here.Wall(index), top, index == accent);
    }
    AddHexagons(given, here, here.Ceiling(), 0.62f * Widened(here));
    HangLamps(given, here, 0.13f);
    AddFloorField(given, here, 0.36f, 0.5f);
    AddFloorRing(given, here);
}

void AddFloorRing(Part::Interior given, Room here)
{
    if (HasOwnFloor(here))
    {
        return;
    }
    float   size = Least(here.depth, here.width) * 0.2f;
    Outline ring = here.Floor().Outline();
    ring.Ring(here.width * 0.5f, here.depth * 0.5f, size, 6);
    ring.Frame(given.inlay, 0.05f, 0.006f);
    ring.Clear();
    ring.Ring(here.width * 0.5f, here.depth * 0.5f, size * 0.8f, 6);
    ring.Frame(given.line, 0.02f, 0.006f);
}

void DressHiveWall(Part::Interior given, Room here, RoomSide wall, float top, bool is_accent)
{
    float rail  = 0.95f;
    int   fins  = PartsOf(wall.width - 0.2f, 0.17f * Widened(here));
    float pitch = (wall.width - 0.2f) / fins;
    for (int fin = 0; fin < fins; ++fin)
    {
        if (wall.IsFree(0.1f + pitch * fin, 0.2f, pitch, rail - 0.2f))
        {
            wall.Box(given.second, 0.1f + pitch * fin + pitch * 0.2f, 0.2f, pitch * 0.6f, rail - 0.24f, 0.07f, 0, 0.03f);
        }
    }
    Band sill = wall.Band(given.trim);
    sill.Add(0, rail - 0.04f);
    sill.Add(0.14f, rail);
    sill.Add(0.14f, rail + 0.05f);
    sill.finish = given.cool;
    sill.Add(0.05f, rail + 0.07f);
    sill.Add(0, rail + 0.07f);
    sill.Run();
    int   bays = PartsOf(wall.width - 0.2f, given.every * Widened(here));
    float size = (wall.width - 0.2f) / bays;
    for (int bay = 0; bay < bays; ++bay)
    {
        float   left  = 0.1f + size * bay + 0.05f;
        float   right = left + size - 0.1f;
        float   low   = rail + 0.14f;
        float   high  = top - 0.06f;
        float   point = Least((high - low) * 0.5f, 0.42f);
        Outline plate = wall.Outline();
        if (right - left < 0.9f || !wall.IsFree(left, low, right - left, high - low))
        {
            continue;
        }
        if (ShowsThing(wall, left, right, low, high))
        {
            AddSmoothPlate(wall, given.panel, left, right, low, high);
            continue;
        }
        plate.Add(left, (low + high) * 0.5f);
        plate.Add(left + point, low);
        plate.Add(right - point, low);
        plate.Add(right, (low + high) * 0.5f);
        plate.Add(right - point, high);
        plate.Add(left + point, high);
        plate.Fill(is_accent && bay == bays / 2 ? given.accent : given.panel, 0.08f, 0.05f);
        plate.Clear();
        plate.Add(left + 0.16f, (low + high) * 0.5f);
        plate.Add(left + point + 0.06f, low + 0.13f);
        plate.Add(right - point - 0.06f, low + 0.13f);
        plate.Add(right - 0.16f, (low + high) * 0.5f);
        plate.Add(right - point - 0.06f, high - 0.13f);
        plate.Add(left + point + 0.06f, high - 0.13f);
        plate.Frame(given.trim, 0.03f, 0.012f, 0, 0.08f);
    }
}

void AddHexagons(Part::Interior given, Room here, RoomSide ceiling, float radius)
{
    float step  = radius * 1.5f;
    float pitch = radius * Math::Sqrt(3.0f);
    int   across = int(here.width / step) + 2;
    int   rows   = int(here.depth / pitch) + 2;
    for (int column = 0; column < across; ++column)
    {
        for (int row = 0; row < rows; ++row)
        {
            float along = step * column + 0.3f;
            float up    = pitch * (row + (column % 2 == 0 ? 0 : 0.5f));
            float size  = radius * 0.94f;
            float reach = radius * 0.9f;
            if (!ceiling.IsFree(along - size, up - reach, 2 * size, 2 * reach))
            {
                continue;
            }
            Outline cell = ceiling.Outline();
            float   luck = ceiling.Chance(column * 100 + row);
            cell.Ring(along, up, size, 6);
            if (luck < 0.3f)
            {
                cell.Frame(given.trim, 0.1f, 0.1f, 0.04f);
                cell.Clear();
                cell.Ring(along, up, size * 0.72f, 6);
                cell.Fill(given.glow, 0.02f);
                continue;
            }
            cell.Fill(luck < 0.65f ? given.second : given.panel, 0.05f + 0.05f * luck, 0.06f);
        }
    }
}

void BuildStripes(Part::Interior given, Room here)
{
    AddFoot(given, here);
    float top   = here.height - 0.3f;
    Band  crown = here.Band(given.trim);
    crown.Add(0, top);
    crown.Add(0.2f, top + 0.06f);
    crown.Add(0.2f, top + 0.1f);
    crown.finish = given.light;
    crown.Add(0.05f, top + 0.12f);
    crown.finish = given.second;
    crown.Add(0.3f, here.height);
    crown.Run();
    int accent = AccentWall(here);
    for (int index = 0; index < here.wall_count; ++index)
    {
        RoomSide wall = here.Wall(index);
        AddDado(given, wall);
        AddStripe(wall, given.accent, 0, 0.2f, top, index == accent);
        AddStripe(wall, given.inlay, 0.24f, 0.13f, top, index == accent);
        AddStripe(wall, given.line, 0.41f, 0.07f, top, index == accent);
    }
    RoomSide ceiling = here.Ceiling();
    int      across  = PartsOf(here.width, 3.4f * Widened(here));
    int      rows    = PartsOf(here.depth, 3.4f * Widened(here));
    for (int column = 0; column < across; ++column)
    {
        for (int row = 0; row < rows; ++row)
        {
            float along = here.width * (column + 0.5f) / across;
            float up    = here.depth * (row + 0.5f) / rows;
            float size  = Least(0.8f * Widened(here), Least(here.width / across, here.depth / rows) * 0.36f);
            if (!ceiling.IsFree(along - size, up - size, 2 * size, 2 * size))
            {
                continue;
            }
            Outline drum = ceiling.Outline();
            drum.Ring(along, up, size, 8);
            drum.Fill(given.trim, 0.16f, 0.1f);
            drum.Clear();
            drum.Ring(along, up, size * 0.72f, 8);
            drum.Fill(given.glow, 0.012f, 0, 0.16f);
            drum.Clear();
            drum.Ring(along, up, size * 0.4f, 8);
            drum.Fill(given.accent, 0.06f, 0.03f, 0.16f);
        }
    }
    HangLamps(given, here, 0.3f);
    AddFloorField(given, here, 0.5f, 0.7f);
}

void AddDado(Part::Interior given, RoomSide wall)
{
    int   bays = PartsOf(wall.width - 0.2f, given.every * 0.5f);
    float size = (wall.width - 0.2f) / bays;
    for (int bay = 0; bay < bays; ++bay)
    {
        float left = 0.1f + size * bay;
        if (wall.IsFree(left, 0.2f, size, 0.74f))
        {
            wall.Box(given.second, left + 0.02f, 0.22f, size - 0.04f, 0.7f, 0.05f, 0.14f, 0.03f);
        }
    }
}

void AddStripe(RoomSide wall, Content::Finish finish, float above, float width, float top, bool climbs)
{
    float   bend   = 0.414f * (above + width * 0.5f);
    float   low    = 1.0f + above + width * 0.5f;
    float   at     = 0;
    Outline stripe = wall.Outline();
    stripe.Add(0, low);
    if (climbs && wall.width > 3.4f)
    {
        float middle = wall.width * 0.42f;
        stripe.Add(middle - bend, low);
        stripe.Add(middle - bend + top - low, top);
        stripe.Line(finish, width, 0.012f);
        stripe.Clear();
        stripe.Add(middle + 0.95f + bend + top - low, top);
        stripe.Add(middle + 0.95f + bend + 2 * (top - low), low);
        stripe.Add(wall.width, low);
        stripe.Line(finish, width, 0.012f);
        return;
    }
    for (int count = 0; count < wall.opening_count; ++count)
    {
        int next = -1;
        for (int opening = 0; opening < wall.opening_count; ++opening)
        {
            if (wall.OpeningFrom(opening) > at && (next < 0 || wall.OpeningFrom(opening) < wall.OpeningFrom(next)))
            {
                next = opening;
            }
        }
        if (next < 0)
        {
            break;
        }
        at = wall.OpeningFrom(next);
        float over = wall.OpeningHigh(next) + rim_width + 0.05f;
        float rise = over - 1.0f;
        float left = at - rim_width - 0.1f;
        float right = wall.OpeningTo(next) + rim_width + 0.1f;
        if (wall.OpeningLow(next) > 0.1f || over + 0.48f > top || left - rise < 0.1f || right + rise > wall.width - 0.1f)
        {
            continue;
        }
        stripe.Add(left - rise - bend, low);
        stripe.Add(left - bend, low + rise);
        stripe.Add(right + bend, low + rise);
        stripe.Add(right + rise + bend, low);
    }
    stripe.Add(wall.width, low);
    stripe.Line(finish, width, 0.012f);
}

void BuildStepped(Part::Interior given, Room here)
{
    AddFoot(given, here);
    float top   = here.height - 0.36f;
    Band  crown = here.Band(given.trim);
    crown.Add(0, top);
    crown.Add(0.1f, top);
    crown.finish = given.light;
    crown.Add(0.1f, top + 0.04f);
    crown.finish = given.second;
    crown.Add(0.1f, top + 0.12f);
    crown.Add(0.22f, top + 0.12f);
    crown.Add(0.22f, top + 0.24f);
    crown.Add(0.34f, top + 0.24f);
    crown.Add(0.34f, here.height);
    crown.Run();
    for (int index = 0; index < here.wall_count; ++index)
    {
        DressSteppedWall(given, here, here.Wall(index), top);
    }
    RoomSide ceiling = here.Ceiling();
    int      across  = PartsOf(here.width - 0.8f, 4 * Widened(here));
    int      rows    = PartsOf(here.depth - 0.8f, 4 * Widened(here));
    for (int column = 0; column < across; ++column)
    {
        for (int row = 0; row < rows; ++row)
        {
            float half  = (here.width - 0.8f) / across * 0.5f - 0.14f;
            float deep  = (here.depth - 0.8f) / rows * 0.5f - 0.14f;
            float along = 0.4f + (here.width - 0.8f) * (column + 0.5f) / across;
            float up    = 0.4f + (here.depth - 0.8f) * (row + 0.5f) / rows;
            if (half < 0.6f || deep < 0.6f || !ceiling.IsFree(along - half, up - deep, 2 * half, 2 * deep))
            {
                continue;
            }
            AddSteppedTray(ceiling, given.trim, along, up, half, deep, 0.05f, 0);
            AddSteppedTray(ceiling, given.accent, along, up, half - 0.16f, deep - 0.16f, 0.05f, 0.05f);
            AddSteppedTray(ceiling, given.second, along, up, half - 0.28f, deep - 0.28f, 0.05f, 0.1f);
            Outline light = ceiling.Outline();
            light.Ring(along, up, Least(half, deep) * 0.36f, 4);
            light.Fill(given.glow, 0.02f, 0, 0.15f);
            light.Clear();
            light.Ring(along, up, Least(half, deep) * 0.46f, 4);
            light.Frame(given.inlay, 0.05f, 0.03f, 0.01f, 0.15f);
        }
    }
    HangLamps(given, here, 0.24f);
    AddFloorField(given, here, 0.62f, 0);
    AddZigzag(given, here);
}

void AddSteppedTray(RoomSide side, Content::Finish finish, float along, float up, float half, float deep, float thick, float ahead)
{
    float   size = Least(half, deep) * 0.14f;
    Outline tray = side.Outline();
    tray.Add(along - half + 2 * size, up - deep);
    tray.Add(along + half - 2 * size, up - deep);
    tray.Add(along + half - 2 * size, up - deep + size);
    tray.Add(along + half - size, up - deep + size);
    tray.Add(along + half - size, up - deep + 2 * size);
    tray.Add(along + half, up - deep + 2 * size);
    tray.Add(along + half, up + deep - 2 * size);
    tray.Add(along + half - size, up + deep - 2 * size);
    tray.Add(along + half - size, up + deep - size);
    tray.Add(along + half - 2 * size, up + deep - size);
    tray.Add(along + half - 2 * size, up + deep);
    tray.Add(along - half + 2 * size, up + deep);
    tray.Add(along - half + 2 * size, up + deep - size);
    tray.Add(along - half + size, up + deep - size);
    tray.Add(along - half + size, up + deep - 2 * size);
    tray.Add(along - half, up + deep - 2 * size);
    tray.Add(along - half, up - deep + 2 * size);
    tray.Add(along - half + size, up - deep + 2 * size);
    tray.Add(along - half + size, up - deep + size);
    tray.Add(along - half + 2 * size, up - deep + size);
    tray.Fill(finish, thick, 0, ahead);
}

void DressSteppedWall(Part::Interior given, Room here, RoomSide wall, float top)
{
    float size = 0.19f;
    float from = 0.1f;
    for (int count = 0; count <= wall.opening_count; ++count)
    {
        int   next = -1;
        float to   = wall.width - 0.1f;
        for (int opening = 0; opening < wall.opening_count; ++opening)
        {
            if (wall.OpeningFrom(opening) >= from - 0.2f && (next < 0 || wall.OpeningFrom(opening) < wall.OpeningFrom(next)))
            {
                next = opening;
            }
        }
        if (next >= 0)
        {
            to = wall.OpeningFrom(next) - rim_width - 0.02f;
        }
        int   bays  = PartsOf(to - from, given.every * 1.15f * Widened(here));
        float pitch = (to - from) / bays;
        for (int bay = 0; bay < bays && pitch > 0.5f; ++bay)
        {
            if (ShowsThing(wall, from + pitch * bay, from + pitch * (bay + 1), 1.0f, top) && wall.IsFree(from + pitch * bay, 0.24f, pitch, top - 0.24f))
            {
                AddSmoothPlate(wall, given.panel, from + pitch * bay + 0.03f, from + pitch * (bay + 1) - 0.03f, 0.24f, top - 0.05f);
                continue;
            }
            AddPyramid(given, wall, from + pitch * bay + 0.03f, from + pitch * (bay + 1) - 0.03f, top - 0.05f, size);
        }
        if (next < 0)
        {
            break;
        }
        from = wall.OpeningTo(next) + rim_width + 0.02f;
    }
}

void AddPyramid(Part::Interior given, RoomSide wall, float left, float right, float top, float size)
{
    float   low    = 0.86f;
    int     steps  = int(Least(3, (right - left - 0.4f) / (2 * size)));
    float   middle = (left + right) * 0.5f;
    Outline shape  = wall.Outline();
    shape.Box(left, 0.2f, right - left, top - 0.2f);
    shape.Fill(given.panel, 0.03f, 0.015f);
    shape.Clear();
    shape.Add(left, 0.2f);
    shape.Add(right, 0.2f);
    AddSkyline(shape, left, right, low, size, steps, 0);
    shape.Fill(given.accent, 0.04f, 0, 0.03f);
    shape.Clear();
    AddSkyline(shape, left, right, low, size, steps, 0.02f);
    shape.Line(given.line, 0.05f, 0.02f, 0, 0.05f);
    shape.Clear();
    AddSkyline(shape, left, right, low, size, steps, 0.1f);
    shape.Line(given.light, 0.022f, 0.012f, 0, 0.03f);
    if (steps > 1)
    {
        shape.Clear();
        shape.Ring(middle, low + size * steps * 0.35f, 0.13f, 4);
        shape.Fill(given.inlay, 0.02f, 0.01f, 0.07f);
    }
}

void AddSkyline(Outline shape, float left, float right, float foot, float size, int steps, float beyond)
{
    float middle = (left + right) * 0.5f;
    float half   = size * (steps + 0.5f) + beyond;
    float low    = foot + beyond;
    shape.Add(right, low);
    for (int step = 0; step < steps; ++step)
    {
        shape.Add(middle + half - size * step, low + size * step);
        shape.Add(middle + half - size * step, low + size * (step + 1));
    }
    for (int step = steps - 1; step >= 0; --step)
    {
        shape.Add(middle - half + size * step, low + size * (step + 1));
        shape.Add(middle - half + size * step, low + size * step);
    }
    shape.Add(left, low);
}

void AddZigzag(Part::Interior given, Room here)
{
    if (HasOwnFloor(here))
    {
        return;
    }
    Outline line = here.Floor().Outline();
    for (int side = 0; side < 2; ++side)
    {
        int   teeth = PartsOf(here.width - 0.9f, 0.5f * Widened(here));
        float size  = (here.width - 0.9f) / teeth;
        float low   = side == 0 ? 0.24f : here.depth - 0.24f;
        float high  = side == 0 ? 0.46f : here.depth - 0.46f;
        line.Clear();
        for (int tooth = 0; tooth < teeth; ++tooth)
        {
            line.Add(0.45f + size * tooth, low);
            line.Add(0.45f + size * (tooth + 0.5f), high);
        }
        line.Add(here.width - 0.45f, low);
        line.Line(given.accent, 0.05f, 0.005f);
    }
}
