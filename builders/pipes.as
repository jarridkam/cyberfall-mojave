void BuildPipework(Part::Pipework given, Strand path)
{
    for (int index = 0; index < path.lines; ++index)
    {
        Strand line = path.Line(index);
        line.Tube(given.surface, given.square);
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
        if (path.IsResting(index))
        {
            AddBrackets(given, path, path.StraightFrom(index), path.StraightTo(index));
        }
        else
        {
            AddGirder(given, path, path.StraightFrom(index), path.StraightTo(index));
        }
    }
    for (int index = 0; index < Spots(path.length, given.hung_every); ++index)
    {
        float at = Spot(0, path.length, given.hung_every, index);
        path.Place(given.hung, path.Position(at) - Vector3(0, path.thickness * 0.5f, 0), path.Yaw(at));
    }
}

int Spots(float length, float every)
{
    return every <= 0 || length <= 0 ? 0 : int(Math::Clamped(Math::Round(length / every), 1, 512));
}

float Spot(float from, float to, float every, int index)
{
    return from + (to - from) * (index + 0.5f) / Spots(to - from, every);
}

void AddCollar(Part::Pipework given, Strand line, float at)
{
    float half = Math::Clamped(line.thickness * 0.125f, 0.02f, 0.08f);
    line.Tube(given.joint, at - half, at + half, line.thickness * given.joint_size, given.square);
}

int Fields(Part::Pipework given, float length)
{
    return given.joint_every > 0 && length > 1.5f * given.joint_every ? int(Math::Round(length / given.joint_every)) : 1;
}

void AddJoints(Part::Pipework given, Strand line)
{
    for (int index = 0; index < line.straights; ++index)
    {
        float from   = line.StraightFrom(index);
        float to     = line.StraightTo(index);
        float inside = Math::Clamped(line.thickness * 0.125f, 0.02f, 0.08f);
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

void AddEnds(Part::Pipework given, Strand line)
{
    float thickness = Math::Maximum(line.thickness * given.joint_size, line.thickness + 0.02f);
    line.Tube(given.joint, 0, 0.08f, thickness);
    line.Tube(given.joint, line.length - 0.08f, line.length, thickness);
}

void AddSlits(Part::Pipework given, Strand line)
{
    float radius = line.thickness * 0.5f;
    float away   = given.square ? radius : radius * 0.97f;
    for (int index = 0; given.lit.exists && index < line.straights; ++index)
    {
        float from  = line.StraightFrom(index);
        float to    = line.StraightTo(index);
        int   count = Fields(given, to - from) * Spots((to - from) / Fields(given, to - from), given.lit_every);
        for (int slit = 0; to - from > 2 * given.lit_length && slit < count; ++slit)
        {
            float at = from + (to - from) * (slit + 0.5f) / count;
            line.Beam(given.lit, line.Position(at - given.lit_length * 0.5f, 0, away), line.Position(at + given.lit_length * 0.5f, 0, away), radius * 0.35f, 0.04f, line.Away(at));
        }
    }
}

void AddBulbs(Part::Pipework given, Strand line)
{
    for (int index = 0; given.bulb.exists && index < Spots(line.length, given.bulb_every); ++index)
    {
        line.Ball(given.bulb, line.Position(Spot(0, line.length, given.bulb_every, index)) - Vector3(0, (line.thickness + given.bulb_size) * 0.5f, 0), given.bulb_size);
    }
}

void AddBrackets(Part::Pipework given, Strand path, float from, float to)
{
    float free   = Math::Minimum(path.width * 0.5f, (to - from) * 0.4f);
    float broad  = Math::Clamped(path.thickness * 0.2f, 0.025f, 0.14f);
    float reach  = path.width * 0.5f + 0.06f;
    float behind = -0.5f * (path.gap + path.thickness);
    float band   = path.thickness * (given.square ? 1.04f : 1.06f) + 0.008f;
    for (int index = 0; given.bracket.exists && index < Spots(to - from - 2 * free, given.bracket_every); ++index)
    {
        float at = Spot(from + free, to - free, given.bracket_every, index);
        path.Beam(given.bracket, path.Position(at, -reach, behind), path.Position(at, reach, behind), broad, Math::Maximum(path.gap, 0.02f), path.Away(at));
        for (int each = 0; !given.lit.exists && each < path.lines; ++each)
        {
            Strand line  = path.Line(each);
            float  shift = (each - (path.lines - 1) * 0.5f) * (path.lines < 2 ? 0.0f : (path.width - path.thickness) / (path.lines - 1));
            float  place = line.Nearest(path.Position(at, shift));
            line.Tube(given.bracket, place - broad * 0.4f, place + broad * 0.4f, band, given.square);
        }
    }
}

void AddGirder(Part::Pipework given, Strand path, float from, float to)
{
    float length = to - from;
    if (given.girder <= 0 || length < 2 * given.girder || Math::Absolute(path.Position(to).y - path.Position(from).y) > length * 0.2f)
    {
        return;
    }
    Content::Finish steel = given.bracket.exists ? given.bracket : given.surface;
    float           chord = Math::Clamped(given.girder * 0.14f, 0.05f, 0.25f);
    float           top   = -0.5f * (path.thickness + chord);
    float           wide  = path.width * 0.5f + chord;
    int             bays  = int(Math::Clamped(Math::Round(length / given.girder), 2, 128));
    float           bay   = length / bays;
    Vector3         side  = path.Level(from, 1) - path.Level(from);

    for (int edge = -1; edge <= 1; edge += 2)
    {
        path.Beam(steel, path.Level(from, edge * wide, top), path.Level(to, edge * wide, top), chord, chord);
        path.Beam(steel, path.Level(from, edge * wide, top - given.girder), path.Level(to, edge * wide, top - given.girder), chord, chord);
        for (int index = 0; index < bays; ++index)
        {
            float begins = index % 2 == 0 ? top - given.girder : top;
            float ends   = index % 2 == 0 ? top : top - given.girder;
            path.Beam(steel, path.Level(from + bay * index, edge * wide, begins), path.Level(from + bay * (index + 1), edge * wide, ends), chord * 0.7f, chord * 0.7f, side);
        }
    }
    for (int index = 0; index <= bays; ++index)
    {
        float at = from + bay * index;
        path.Beam(steel, path.Level(at, -wide, top), path.Level(at, wide, top), chord * 0.6f, chord * 0.6f);
        path.Beam(steel, path.Level(at, -wide, top - given.girder), path.Level(at, wide, top - given.girder), chord * 0.6f, chord * 0.6f);
    }
}
