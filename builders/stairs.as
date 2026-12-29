void plan_stairs(part::stairs stairs, curve path)
{
    path.width  = stairs.width;
    path.margin = 0;
}

void box_across(curve path, content::finish finish, float left, float right, float from, float to, float top, float bottom)
{
    profile block = path.profile(finish);
    float   start = path.position(from).y;
    float   end   = path.position(to).y;
    block.capped = true;
    block.add(left, bottom - start, left, bottom - end);
    block.add(left, top - start, left, top - end);
    block.add(right, top - start, right, top - end);
    block.add(right, bottom - start, right, bottom - end);
    block.add(left, bottom - start, left, bottom - end);
    block.sweep(from, to);
}

void build_stairs(part::stairs stairs, curve path)
{
    float half  = stairs.width * 0.5;
    int   steps = math::maximum(1, int(math::round(path.length / stairs.going)));
    float going = path.length / steps;
    for (int index = 0; index < steps; ++index)
    {
        float low  = path.position(index * going).y;
        float high = path.position((index + 1) * going).y;
        box_across(path, stairs.step, -half, half, index * going, (index + 1) * going, math::maximum(low, high), math::minimum(low, high) - 0.3);
    }
    for (float side = -half; side <= half; side += stairs.width)
    {
        profile rail = path.profile(stairs.metal);
        rail.capped = true;
        rail.add(side - 0.04, stairs.rail);
        rail.add(side - 0.04, stairs.rail + 0.08);
        rail.add(side + 0.04, stairs.rail + 0.08);
        rail.add(side + 0.04, stairs.rail);
        rail.add(side - 0.04, stairs.rail);
        rail.sweep();
        for (float at = 0.2; at < path.length - 0.2; at += 1.6)
        {
            float foot = path.position(at).y;
            box_across(path, stairs.metal, side - 0.03, side + 0.03, at, at + 0.06, foot + stairs.rail, foot - 0.1);
        }
    }
}
