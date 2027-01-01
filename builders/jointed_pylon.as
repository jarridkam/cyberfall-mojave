Vector3 Unit(Vector3 way)
{
    return way.length > 0.0001 ? way.normalized : Vector3(0, 1, 0);
}

Vector3 Without(Vector3 way, Vector3 along)
{
    return way - along * way.Dot(along);
}

void Drum(Part::JointedPylon arm, Strand path, Vector3 middle, Vector3 axis, float size, float half)
{
    Vector3 facing = Unit(Without(Math::Absolute(axis.y) > 0.9 ? Vector3(1, 0, 0) : Vector3(0, 1, 0), axis));
    path.Beam(arm.steel, middle - axis * half, middle + axis * half, size, size, facing, size * 0.5);
    for (float side = -1; side < 2; side += 2)
    {
        path.Beam(arm.paint, middle + axis * (side * half), middle + axis * (side * (half + 0.05)), size * 0.74, size * 0.74, facing, size * 0.37);
        path.Beam(arm.light, middle + axis * (side * (half + 0.05)), middle + axis * (side * (half + 0.07)), size * 0.26, size * 0.26, facing, size * 0.13);
        path.Beam(arm.steel, middle + axis * (side * (half + 0.07)), middle + axis * (side * (half + 0.09)), size * 0.14, size * 0.14, facing, size * 0.07);
    }
}

void Limb(Part::JointedPylon arm, Strand path, Vector3 from, Vector3 to, Vector3 axis, Vector3 back, float wide, float tall)
{
    Vector3 way    = Unit(to - from);
    Vector3 facing = Unit(Without(back, way));
    float   length = (to - from).Dot(way);
    float   ends   = tall * 0.5;
    path.Beam(arm.steel, from, to, wide * 0.56, tall * 0.56, facing, 0.05);
    for (float side = -1; side < 2; side += 2)
    {
        Vector3 away = axis * (side * wide * 0.42);
        path.Beam(arm.shell, from + way * ends + away, to - way * ends + away, wide * 0.16, tall, facing, 0.04);
        path.Beam(arm.line, from + way * (ends + 0.3) + axis * (side * (wide * 0.5 + 0.01)), to - way * (ends + 0.3) + axis * (side * (wide * 0.5 + 0.01)), 0.02, 0.035, facing);
    }
    int ribs = int(Math::Maximum(1, Math::Round(length / 1.3)));
    for (int rib = 1; rib < ribs; ++rib)
    {
        Vector3 middle = from + way * (length * rib / ribs);
        path.Beam(arm.steel, middle - way * 0.07, middle + way * 0.07, wide * 1.06, tall * 1.08, facing, 0.05);
    }
    Vector3 plate = from + way * (length * 0.5) + facing * (tall * 0.5);
    path.Beam(arm.paint, plate - way * (length * 0.2), plate + way * (length * 0.2), wide * 0.62, 0.07, facing, 0.02);
}

void Ram(Part::JointedPylon arm, Strand path, Vector3 from, Vector3 to, Vector3 axis, float size)
{
    Vector3 way    = Unit(to - from);
    Vector3 facing = Unit(axis.Cross(way));
    float   length = (to - from).Dot(way);
    path.Beam(arm.steel, from, from + way * (length * 0.58), size, size, facing, size * 0.5);
    path.Beam(arm.paint, from + way * (length * 0.5), from + way * (length * 0.58), size * 1.25, size * 1.25, facing, size * 0.6);
    path.Beam(arm.chrome, from + way * (length * 0.58), to, size * 0.55, size * 0.55, facing, size * 0.27);
}

void Foot(Part::JointedPylon arm, Strand path, Vector3 place, Vector3 away, Vector3 axis, float size)
{
    Vector3 up = Unit(axis.Cross(away));
    path.Beam(arm.concrete, place - away * 0.3, place + away * 0.3, size * 2.1, size * 2.5, up, size * 0.35);
    path.Beam(arm.shell, place + away * 0.3, place + away * 0.4, size * 1.75, size * 2.15, up, size * 0.3);
    for (float side = -1; side < 2; side += 2)
    {
        for (float high = -1; high < 2; high += 2)
        {
            Vector3 bolt = place + axis * (side * size * 0.66) + up * (high * size * 0.86);
            path.Beam(arm.steel, bolt + away * 0.4, bolt + away * 0.5, 0.17, 0.17, up, 0.085);
        }
        path.Beam(arm.steel, place + away * 0.35 + axis * (side * size * 0.52), place + away * (0.5 + size) + axis * (side * size * 0.52), size * 0.2, size * 0.95, up, 0.08);
    }
}

void BuildJointedPylon(Part::JointedPylon arm, Strand path)
{
    float   lift  = path.thickness * 0.5 + path.gap;
    Vector3 start = path.Position(0);
    Vector3 end   = path.Position(path.length);
    Vector3 away   = path.IsResting(0) ? path.Away(0) : Unit(path.Position(0.05) - start);
    Vector3 under = path.IsResting(path.straights - 1) ? path.Away(path.length) : Unit(path.Position(path.length - 0.05) - end);
    if (Math::Absolute(away.y) < 0.5 && under.y > 0.5)
    {
        Vector3 other = start;
        Vector3 way   = away;
        start = end;
        end   = other;
        away   = under;
        under = way;
    }
    start = path.IsResting(0) ? start - away * lift : start;
    end   = path.IsResting(path.straights - 1) ? end - under * lift : end;
    float   size     = arm.size;
    Vector3 shoulder = start + away * (0.5 + size * 0.85);
    Vector3 wrist    = end + under * (0.3 + size * 0.6);
    Vector3 span     = wrist - shoulder;
    Vector3 way      = Unit(span);
    float   reach    = span.Dot(way);
    Vector3 sideways = Without(away - Vector3(0, 1, 0) * (Math::Absolute(away.y) > 0.5 ? 0 : 1), way);
    if (sideways.Dot(sideways) < 0.02)
    {
        sideways = Without(path.Level(path.length * 0.5, 1) - path.Level(path.length * 0.5), way);
    }
    Vector3 bow   = Unit(sideways);
    Vector3 axis  = Unit(way.Cross(bow));
    Vector3 elbow = shoulder + way * (reach * arm.elbow_at) + bow * (reach * arm.bow);
    Foot(arm, path, start, away, axis, size);
    Limb(arm, path, shoulder, elbow, axis, bow, size * 0.95, size * 0.9);
    Limb(arm, path, elbow, wrist, axis, bow, size * 0.8, size * 0.72);
    Drum(arm, path, shoulder, axis, size * 1.15, size * 0.68);
    Drum(arm, path, elbow, axis, size * 1.1, size * 0.6);
    Drum(arm, path, wrist, axis, size * 0.9, size * 0.5);
    if (reach > size * 3)
    {
        for (float side = -1; side < 2; side += 2)
        {
            Vector3 beside = axis * (side * size * 0.24);
            Ram(arm, path, shoulder + (elbow - shoulder) * 0.42 - bow * (size * 0.42) + beside, elbow + (wrist - elbow) * 0.42 - bow * (size * 0.36) + beside, axis, size * 0.24);
        }
    }
    Vector3 facing = Unit(Without(Math::Absolute(under.y) > 0.9 ? way : Vector3(0, 1, 0), under));
    path.Beam(arm.steel, wrist, end + under * 0.24, size * 0.7, size * 0.7, facing, size * 0.16);
    path.Beam(arm.shell, end + under * 0.28, end + under * 0.1, arm.head, arm.head, facing, arm.head * 0.29);
    path.Beam(arm.concrete, end + under * 0.1, end - under * 0.06, arm.head * 1.12, arm.head * 1.12, facing, arm.head * 0.33);
    path.Beam(arm.light, end + under * 0.2, end + under * 0.23, arm.head * 1.02, arm.head * 1.02, facing, arm.head * 0.3);
}
