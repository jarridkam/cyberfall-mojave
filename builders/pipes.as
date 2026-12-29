void build_pipework(part::pipework given, strand path)
{
    for (int index = 0; index < path.lines; ++index)
    {
        strand line = path.line(index);
        line.tube(given.surface, given.square);
        if (path.slack > 0)
        {
            AddEnds(given, line);
        }
        else
        {
            AddJoints(given, line);
        }
        AddSlits(given, line);
        AddBulbs(given, line);
    }
    for (int index = 0; path.slack <= 0 && index < path.straights; ++index)
    {
        if (path.is_resting(index))
        {
            AddBrackets(given, path, path.straight_from(index), path.straight_to(index));
        }
        else
        {
            AddGirder(given, path, path.straight_from(index), path.straight_to(index));
        }
    }
    for (int index = 0; index < Spots(path.length, given.hung_every); ++index)
    {
        float at = Spot(0, path.length, given.hung_every, index);
        path.place(given.hung, path.position(at) - vector3(0, path.thickness * 0.5f, 0), path.yaw(at));
    }
}

int Spots(float length, float every)
{
    return every <= 0 || length <= 0 ? 0 : int(math::clamped(math::round(length / every), 1, 512));
}

float Spot(float from, float to, float every, int index)
{
    return from + (to - from) * (index + 0.5f) / Spots(to - from, every);
}

void AddCollar(part::pipework given, strand line, float at)
{
    float half = math::clamped(line.thickness * 0.125f, 0.02f, 0.08f);
    line.tube(given.joint, at - half, at + half, line.thickness * given.joint_size, given.square);
}

int Fields(part::pipework given, float length)
{
    return given.joint_every > 0 && length > 1.5f * given.joint_every ? int(math::round(length / given.joint_every)) : 1;
}

void AddJoints(part::pipework given, strand line)
{
    for (int index = 0; index < line.straights; ++index)
    {
        float from   = line.straight_from(index);
        float to     = line.straight_to(index);
        float inside = math::clamped(line.thickness * 0.125f, 0.02f, 0.08f);
        if (to - from > 6 * inside && from > 0.01f)
        {
            AddCollar(given, line, from + inside);
        }
        if (to - from > 6 * inside && to < line.length - 0.01f)
        {
            AddCollar(given, line, to - inside);
        }
        for (int field = 1; field < Fields(given, to - from); ++field)
        {
            AddCollar(given, line, from + (to - from) * field / Fields(given, to - from));
        }
    }
}

void AddEnds(part::pipework given, strand line)
{
    float thickness = math::maximum(line.thickness * given.joint_size, line.thickness + 0.02f);
    line.tube(given.joint, 0, 0.08f, thickness);
    line.tube(given.joint, line.length - 0.08f, line.length, thickness);
}

void AddSlits(part::pipework given, strand line)
{
    float radius = line.thickness * 0.5f;
    float away   = given.square ? radius : radius * 0.97f;
    for (int index = 0; given.lit.exists && index < line.straights; ++index)
    {
        float from  = line.straight_from(index);
        float to    = line.straight_to(index);
        int   count = Fields(given, to - from) * Spots((to - from) / Fields(given, to - from), given.lit_every);
        for (int slit = 0; to - from > 2 * given.lit_length && slit < count; ++slit)
        {
            float at = from + (to - from) * (slit + 0.5f) / count;
            line.beam(given.lit, line.position(at - given.lit_length * 0.5f, 0, away), line.position(at + given.lit_length * 0.5f, 0, away), radius * 0.35f, 0.04f, line.away(at));
        }
    }
}

void AddBulbs(part::pipework given, strand line)
{
    for (int index = 0; given.bulb.exists && index < Spots(line.length, given.bulb_every); ++index)
    {
        line.ball(given.bulb, line.position(Spot(0, line.length, given.bulb_every, index)) - vector3(0, (line.thickness + given.bulb_size) * 0.5f, 0), given.bulb_size);
    }
}

void AddBrackets(part::pipework given, strand path, float from, float to)
{
    float free   = math::minimum(path.width * 0.5f, (to - from) * 0.4f);
    float broad  = math::clamped(path.thickness * 0.2f, 0.025f, 0.14f);
    float reach  = path.width * 0.5f + 0.06f;
    float behind = -0.5f * (path.gap + path.thickness);
    float band   = path.thickness * (given.square ? 1.04f : 1.06f) + 0.008f;
    for (int index = 0; given.bracket.exists && index < Spots(to - from - 2 * free, given.bracket_every); ++index)
    {
        float at = Spot(from + free, to - free, given.bracket_every, index);
        path.beam(given.bracket, path.position(at, -reach, behind), path.position(at, reach, behind), broad, math::maximum(path.gap, 0.02f), path.away(at));
        for (int each = 0; !given.lit.exists && each < path.lines; ++each)
        {
            strand line  = path.line(each);
            float  shift = (each - (path.lines - 1) * 0.5f) * (path.lines < 2 ? 0.0f : (path.width - path.thickness) / (path.lines - 1));
            float  place = line.nearest(path.position(at, shift));
            line.tube(given.bracket, place - broad * 0.4f, place + broad * 0.4f, band, given.square);
        }
    }
}

void AddGirder(part::pipework given, strand path, float from, float to)
{
    float length = to - from;
    if (given.girder <= 0 || length < 2 * given.girder || math::absolute(path.position(to).y - path.position(from).y) > length * 0.2f)
    {
        return;
    }
    content::finish steel = given.bracket.exists ? given.bracket : given.surface;
    float           chord = math::clamped(given.girder * 0.14f, 0.05f, 0.25f);
    float           top   = -0.5f * (path.thickness + chord);
    float           wide  = path.width * 0.5f + chord;
    int             bays  = int(math::clamped(math::round(length / given.girder), 2, 128));
    float           bay   = length / bays;
    vector3         side  = path.level(from, 1) - path.level(from);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.beam(steel, path.level(from, edge * wide, top), path.level(to, edge * wide, top), chord, chord);
        path.beam(steel, path.level(from, edge * wide, top - given.girder), path.level(to, edge * wide, top - given.girder), chord, chord);
        for (int index = 0; index < bays; ++index)
        {
            float begins = index % 2 == 0 ? top - given.girder : top;
            float ends   = index % 2 == 0 ? top : top - given.girder;
            path.beam(steel, path.level(from + bay * index, edge * wide, begins), path.level(from + bay * (index + 1), edge * wide, ends), chord * 0.7f, chord * 0.7f, side);
        }
    }
    for (int index = 0; index <= bays; ++index)
    {
        float at = from + bay * index;
        path.beam(steel, path.level(at, -wide, top), path.level(at, wide, top), chord * 0.6f, chord * 0.6f);
        path.beam(steel, path.level(at, -wide, top - given.girder), path.level(at, wide, top - given.girder), chord * 0.6f, chord * 0.6f);
    }
}
