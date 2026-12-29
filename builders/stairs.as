void PlanStairs(Part::Stairs stairs, Curve path)
{
    path.width  = stairs.width;
    path.margin = 0;
}

void BoxAcross(Curve path, Content::Finish finish, float left, float right, float from, float to, float top, float bottom)
{
    Profile block = path.Profile(finish);
    float   start = path.Position(from).y;
    float   end   = path.Position(to).y;
    block.capped = true;
    block.Add(left, bottom - start, left, bottom - end);
    block.Add(left, top - start, left, top - end);
    block.Add(right, top - start, right, top - end);
    block.Add(right, bottom - start, right, bottom - end);
    block.Add(left, bottom - start, left, bottom - end);
    block.Sweep(from, to);
}

void BuildStairs(Part::Stairs stairs, Curve path)
{
    float half  = stairs.width * 0.5;
    int   steps = Math::Maximum(1, int(Math::Round(path.length / stairs.going)));
    float going = path.length / steps;
    for (int index = 0; index < steps; ++index)
    {
        float low  = path.Position(index * going).y;
        float high = path.Position((index + 1) * going).y;
        BoxAcross(path, stairs.step, -half, half, index * going, (index + 1) * going, Math::Maximum(low, high), Math::Minimum(low, high) - 0.3);
    }
    for (float side = -half; side <= half; side += stairs.width)
    {
        Profile rail = path.Profile(stairs.metal);
        rail.capped = true;
        rail.Add(side - 0.04, stairs.rail);
        rail.Add(side - 0.04, stairs.rail + 0.08);
        rail.Add(side + 0.04, stairs.rail + 0.08);
        rail.Add(side + 0.04, stairs.rail);
        rail.Add(side - 0.04, stairs.rail);
        rail.Sweep();
        for (float at = 0.2; at < path.length - 0.2; at += 1.6)
        {
            float foot = path.Position(at).y;
            BoxAcross(path, stairs.metal, side - 0.03, side + 0.03, at, at + 0.06, foot + stairs.rail, foot - 0.1);
        }
    }
}
