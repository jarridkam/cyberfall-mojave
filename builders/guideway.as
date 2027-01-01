const float rib_outer   = 0.94;
const float rib_inner   = 0.66;
const float copper_edge = 0.63;
const float rib_high    = 0.05;
const float copper_high = 0.03;
const float seam_wide   = 0.035;
const float gap         = 0.045;

float HeightAt(Curve path, float at, float reach)
{
    return Math::Maximum(path.AboveGround(at), Math::Maximum(path.AboveGround(at, reach), path.AboveGround(at, -reach)));
}

int PiecesOf(Curve path, float every)
{
    return Math::Maximum(1, int(Math::Round(path.length / Math::Maximum(every, 1))));
}

void PlanGuideway(Part::Guideway way, Curve path)
{
    path.width  = way.foot * 2;
    path.margin = way.rim;
}

void SweepBox(Curve path, Content::Finish finish, float from, float to, float left, float right, float bottom, float top)
{
    Profile box = path.Profile(finish);
    box.capped = true;
    box.Add(left, bottom);
    box.Add(left, top);
    box.Add(right, top);
    box.Add(right, bottom);
    box.Add(left, bottom);
    box.Sweep(from, to);
}

void AddRightSide(Part::Guideway way, Profile body, float foot, float deep, float end_deep, bool stands, float inset)
{
    float outer = foot + way.rim - inset;
    body.Add(foot, 0);
    body.Add(foot + way.rim * 0.34 + inset, way.wall - inset);
    body.Add(outer - 0.08, way.wall - inset);
    body.Add(outer, way.wall - 0.08 - inset);
    body.Add(outer, -0.16);
    body.finish = inset > 0 ? way.seam : way.band;
    body.Add(outer, -0.40);
    body.finish = inset > 0 ? way.seam : way.concrete;
    if (stands)
    {
        body.Add(outer, -deep, outer, -end_deep);
        return;
    }
    body.Add(outer, -way.deep * 0.62);
    body.finish = inset > 0 ? way.seam : way.line;
    body.Add(outer - 0.03, -way.deep * 0.62 - 0.03);
    body.finish = inset > 0 ? way.seam : way.concrete;
    body.Add(outer - way.rim * 0.8, -way.deep + inset);
}

void AddLeftSide(Part::Guideway way, Profile body, float foot, float deep, float end_deep, bool stands, float inset)
{
    float outer = foot + way.rim - inset;
    if (stands)
    {
        body.Add(-outer, -deep, -outer, -end_deep);
    }
    else
    {
        body.Add(-outer + way.rim * 0.8, -way.deep + inset);
        body.Add(-outer + 0.03, -way.deep * 0.62 - 0.03);
        body.finish = inset > 0 ? way.seam : way.line;
        body.Add(-outer, -way.deep * 0.62);
        body.finish = inset > 0 ? way.seam : way.concrete;
    }
    body.Add(-outer, -0.40);
    body.finish = inset > 0 ? way.seam : way.band;
    body.Add(-outer, -0.16);
    body.finish = inset > 0 ? way.seam : way.concrete;
    body.Add(-outer, way.wall - 0.08 - inset);
    body.Add(-outer + 0.08, way.wall - inset);
    body.Add(-foot - way.rim * 0.34 - inset, way.wall - inset);
    body.Add(-foot, 0);
}

void SweepBody(Part::Guideway way, Curve path, float from, float to, float inset)
{
    float reach  = way.foot + way.rim;
    float high   = HeightAt(path, from, reach);
    float end    = HeightAt(path, to, reach);
    bool  stands = Math::Minimum(high, end) < way.deep + 1.2;
    Profile body = path.Profile(inset > 0 ? way.seam : way.concrete);
    body.capped = inset == 0;
    AddRightSide(way, body, way.foot, high + 0.6, end + 0.6, stands, inset);
    AddLeftSide(way, body, way.foot, high + 0.6, end + 0.6, stands, inset);
    body.Sweep(from, to);
}

void LayStrip(Part::Guideway way, Curve path, float up)
{
    Profile strip = path.Profile(way.rib);
    strip.along = true;
    strip.Add(-rib_outer, up);
    strip.Add(-rib_outer + 0.05, up + rib_high);
    strip.Add(-rib_inner, up + rib_high);
    strip.finish = way.glow_line;
    strip.Add(-copper_edge, up + copper_high);
    strip.finish = way.copper;
    strip.Add(copper_edge, up + copper_high);
    strip.finish = way.glow_line;
    strip.Add(rib_inner, up + rib_high);
    strip.finish = way.rib;
    strip.Add(rib_outer - 0.05, up + rib_high);
    strip.Add(rib_outer, up);
    strip.Sweep();
    int plates = PiecesOf(path, way.plate);
    for (int index = 0; index <= plates; ++index)
    {
        path.Lay(way.seam, Math::Minimum(Math::Maximum(index * path.length / plates, seam_wide), path.length - seam_wide), 0, seam_wide, copper_edge * 2, 0, up + copper_high + 0.006);
    }
}

void SetLight(Part::Guideway way, Curve path, float at, float foot, float side)
{
    float outer = foot + way.rim;
    float half  = 0.19;
    SweepBox(path, way.seam, at - half - 0.04, at + half + 0.04, side > 0 ? outer - 0.02 : -outer - 0.012, side > 0 ? outer + 0.012 : -outer + 0.02, 0.0, 0.2);
    SweepBox(path, way.lamp, at - half, at + half, side > 0 ? outer - 0.02 : -outer - 0.022, side > 0 ? outer + 0.022 : -outer + 0.02, 0.04, 0.16);
    for (int layer = 0; layer < 2; ++layer)
    {
        float   grow  = layer == 0 ? 0.03 : 0.0;
        float   low   = way.wall * 0.36 - grow;
        float   high  = way.wall * 0.66 + grow;
        float   lean  = way.rim * 0.34 / way.wall;
        float   proud = 0.012 + layer * 0.008;
        Profile face  = path.Profile(layer == 0 ? way.seam : way.lamp);
        if (side > 0)
        {
            face.Add(foot + low * lean - proud, low);
            face.Add(foot + high * lean - proud, high);
        }
        else
        {
            face.Add(-foot - high * lean + proud, high);
            face.Add(-foot - low * lean + proud, low);
        }
        face.Sweep(at - half - grow, at + half + grow);
    }
}

void SweepColumn(Content::Pylon pylon, Curve path, float at, float side, float radius, float bottom, float top)
{
    float band = bottom + 3.6;
    for (int index = 0; index < 5; ++index)
    {
        float   near  = -Math::Cos(15 + 30 * index) * radius;
        float   far   = -Math::Cos(45 + 30 * index) * radius;
        float   wide  = Math::Sin(15 + 30 * index) * radius;
        float   end   = Math::Sin(45 + 30 * index) * radius;
        Profile slice = path.Profile(pylon.concrete);
        slice.capped = index == 0 || index == 4;
        slice.Add(side - wide, bottom, side - end, bottom);
        slice.Add(side - wide, band, side - end, band);
        slice.finish = pylon.band;
        slice.Add(side - wide, band + 0.5, side - end, band + 0.5);
        slice.finish = pylon.concrete;
        slice.Add(side - wide, top, side - end, top);
        slice.Add(side + wide, top, side + end, top);
        slice.Add(side + wide, band + 0.5, side + end, band + 0.5);
        slice.finish = pylon.band;
        slice.Add(side + wide, band, side + end, band);
        slice.finish = pylon.concrete;
        slice.Add(side + wide, bottom, side + end, bottom);
        slice.Sweep(at + near, at + far);
    }
}

void SweepHead(Curve path, Content::Finish concrete, float at, float side, float half, float top, float high, float deep)
{
    Profile head = path.Profile(concrete);
    head.capped = true;
    head.Add(side - half + high * 0.7, top - high);
    head.Add(side - half, top - high * 0.55);
    head.Add(side - half, top);
    head.Add(side + half, top);
    head.Add(side + half, top - high * 0.55);
    head.Add(side + half - high * 0.7, top - high);
    head.Add(side - half + high * 0.7, top - high);
    head.Sweep(at - deep, at + deep);
}

void SweepSlant(Curve path, Content::Finish finish, float from, float to, float low_side, float low, float high_side, float high, float half, float high_half)
{
    Profile leg = path.Profile(finish);
    leg.capped = true;
    leg.Add(low_side - half, low);
    leg.Add(high_side - high_half, high);
    leg.Add(high_side + high_half, high);
    leg.Add(low_side + half, low);
    leg.Add(low_side - half, low);
    leg.Sweep(from, to);
}

bool CanStand(Part::Guideway way, Curve path, float at, float side, float radius)
{
    return at > 2 && at < path.length - 2 && path.AboveGround(at, side) > way.deep + 2 && !path.PassesOver(at, side, radius + 0.4);
}

float GroundAt(Curve path, float at, float side)
{
    return -path.AboveGround(at, side) - 1;
}

void SetRound(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    SweepHead(path, pylon.concrete, at, 0, pylon.thick + 0.55, -way.deep, 0.95, pylon.thick + 0.15);
    SweepColumn(pylon, path, at, 0, pylon.thick, GroundAt(path, at, 0), -way.deep - 0.9);
}

void SetTwin(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    float top = -way.deep;
    float mid = (top + GroundAt(path, at, 0)) * 0.5;
    SweepHead(path, pylon.concrete, at, 0, way.foot + 0.2, top, 0.9, pylon.thick * 0.75);
    for (float side = -1; side < 2; side += 2)
    {
        SweepColumn(pylon, path, at, side * 1.4, pylon.thick * 0.62, GroundAt(path, at, side * 1.4), top - 0.8);
    }
    if (top - mid > 2.4)
    {
        SweepBox(path, pylon.concrete, at - pylon.thick * 0.4, at + pylon.thick * 0.4, -1.4, 1.4, mid - 0.35, mid + 0.35);
        SweepBox(path, pylon.line, at - pylon.thick * 0.4 - 0.015, at + pylon.thick * 0.4 + 0.015, -0.85, 0.85, mid - 0.03, mid + 0.03);
    }
}

void SetFork(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    float top    = -way.deep;
    float ground = GroundAt(path, at, 0);
    float split  = Math::Maximum(top - 4.2, (top + ground) * 0.5);
    float deep   = pylon.thick * 0.8;
    SweepSlant(path, pylon.concrete, at - deep, at + deep, 0, ground, 0, split + 0.1, pylon.thick * 1.15, pylon.thick * 0.85);
    SweepBox(path, pylon.band, at - deep - 0.02, at + deep + 0.02, -pylon.thick * 0.9, pylon.thick * 0.9, split - 0.75, split - 0.3);
    for (float side = -1; side < 2; side += 2)
    {
        SweepSlant(path, pylon.concrete, at - deep, at + deep, side * pylon.thick * 0.42, split, side * (way.foot - 0.35), top, pylon.thick * 0.43, 0.42);
        SweepSlant(path, pylon.line, at - deep - 0.015, at + deep + 0.015, side * (pylon.thick * 0.42 + 0.04), split + 0.5, side * (way.foot - 0.38), top - 0.35, 0.025, 0.025);
    }
}

void SetBlade(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    float top    = -way.deep;
    float ground = GroundAt(path, at, 0);
    float foot   = pylon.thick * 1.25;
    float head   = way.foot + 0.15;
    float half   = pylon.thick * 0.42;
    for (int slice = 0; slice < 3; ++slice)
    {
        float   in_from = slice == 0 ? 0.35 : 0.0;
        float   in_to   = slice == 2 ? 0.35 : 0.0;
        Profile body    = path.Profile(pylon.concrete);
        body.capped = slice != 1;
        body.Add(-foot + in_from, ground, -foot + in_to, ground);
        body.Add(-head + in_from, top, -head + in_to, top);
        body.Add(head - in_from, top, head - in_to, top);
        body.Add(foot - in_from, ground, foot - in_to, ground);
        body.Sweep(slice == 0 ? at - half : slice == 1 ? at - half * 0.4 : at + half * 0.4, slice == 0 ? at - half * 0.4 : slice == 1 ? at + half * 0.4 : at + half);
    }
    for (float side = -1; side < 2; side += 2)
    {
        float from = side < 0 ? at - half - 0.03 : at + half - 0.02;
        SweepBox(path, way.seam,    from - 0.005, from + 0.055, -0.22, 0.22, ground + 3.4, top - 0.7);
        SweepBox(path, pylon.line,  from - 0.02,  from + 0.07,  -0.03, 0.03, ground + 3.6, top - 0.9);
        SweepBox(path, pylon.band,  from,         from + 0.05,  -foot * 0.82, foot * 0.82, ground + 2.5, ground + 3.0);
    }
}

void SetSide(Part::Guideway way, Content::Pylon pylon, Curve path, float at, float side)
{
    float top    = -way.deep;
    float place  = side * (way.foot + way.rim + pylon.thick + 0.25);
    float ground = GroundAt(path, at, place);
    float deep   = pylon.thick * 0.72;
    float inner  = place - side * pylon.thick * 0.7;
    Profile arm = path.Profile(pylon.concrete);
    arm.capped = true;
    if (side > 0)
    {
        arm.Add(-way.foot + 0.3, top - 0.55);
        arm.Add(-way.foot + 0.1, top);
        arm.Add(inner, top);
        arm.Add(inner, top - 2.1);
        arm.Add(-way.foot + 0.3, top - 0.55);
    }
    else
    {
        arm.Add(inner, top - 2.1);
        arm.Add(inner, top);
        arm.Add(way.foot - 0.1, top);
        arm.Add(way.foot - 0.3, top - 0.55);
        arm.Add(inner, top - 2.1);
    }
    arm.Sweep(at - deep * 0.8, at + deep * 0.8);
    SweepColumn(pylon, path, at, place, pylon.thick * 0.9, ground, way.wall + 0.25);
    SweepBox(path, pylon.steel, at - pylon.thick, at + pylon.thick, place - pylon.thick, place + pylon.thick, way.wall + 0.2, way.wall + 0.45);
    SweepBox(path, pylon.line, at - pylon.thick * 0.7, at + pylon.thick * 0.7, place - pylon.thick * 0.7, place + pylon.thick * 0.7, way.wall + 0.44, way.wall + 0.48);
    SweepSlant(path, pylon.line, at - deep * 0.8 - 0.015, at + deep * 0.8 + 0.015, inner - side * 0.15, top - 1.55, inner - side * 0.15, top - 0.35, 0.025, 0.025);
}

void SetFrame(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    float top    = -way.deep - 0.35;
    float ground = GroundAt(path, at, 0) + 0.6;
    float half   = 0.15;
    float apart  = 0.9;
    int   floors = Math::Maximum(1, int(Math::Round((top - ground) / 3.2)));
    SweepBox(path, pylon.steel, at - apart - 0.3, at + apart + 0.3, -1.6, 1.6, top, top + 0.36);
    SweepBox(path, pylon.concrete, at - apart - 0.6, at + apart + 0.6, -2.7, 2.7, ground - 0.8, ground + 0.75);
    for (float along = -1; along < 2; along += 2)
    {
        float middle = at + along * apart;
        for (float side = -1; side < 2; side += 2)
        {
            SweepSlant(path, pylon.steel, middle - half, middle + half, side * 2.1, ground, side * 1.3, top, half * 1.1, half * 1.1);
        }
        for (int floor = 0; floor < floors; ++floor)
        {
            float low       = ground + (top - ground) * floor / floors;
            float high      = ground + (top - ground) * (floor + 1) / floors;
            float low_side  = 2.1 - 0.8 * floor / floors;
            float high_side = 2.1 - 0.8 * (floor + 1) / floors;
            float way_up    = floor % 2 == 0 ? 1 : -1;
            SweepSlant(path, pylon.steel, middle - 0.06, middle + 0.06, -low_side * way_up, low, high_side * way_up, high, 0.09, 0.09);
            SweepSlant(path, pylon.steel, middle - 0.06, middle + 0.06, low_side * way_up, low, -high_side * way_up, high, 0.09, 0.09);
            SweepBox(path, floor + 1 == floors ? pylon.steel : pylon.band, middle - 0.1, middle + 0.1, -high_side, high_side, high - 0.12, high + 0.12);
        }
    }
    for (int floor = 0; floor < floors; ++floor)
    {
        float high = ground + (top - ground) * (floor + 1) / floors;
        float side = 2.1 - 0.8 * (floor + 1) / floors;
        for (float edge = -1; edge < 2; edge += 2)
        {
            SweepBox(path, pylon.steel, at - apart, at + apart, edge * side - 0.1, edge * side + 0.1, high - 0.1, high + 0.1);
        }
    }
    SweepBox(path, pylon.line, at - apart - half - 0.02, at + apart + half + 0.02, -1.25, 1.25, top + 0.05, top + 0.09);
}

float RoadEdge(Curve path, float at, float way)
{
    for (float side = 0; side < 20; side += 0.25)
    {
        if (!path.PassesOver(at, side * way, 0.1))
        {
            return path.PassesOver(at, (side + 1.5) * way, 1.2) ? -1 : side;
        }
    }
    return -1;
}

bool SetPortal(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    float left  = RoadEdge(path, at, -1) - way.kerbside;
    float right = RoadEdge(path, at, 1) - way.kerbside;
    if (left < way.foot || right < way.foot || at < 1 || at > path.length - 1 || path.AboveGround(at) < way.deep + 4)
    {
        return false;
    }
    float   leg  = pylon.thick * 0.46;
    float   deep = leg * 1.25;
    float   top  = -way.deep;
    Profile beam = path.Profile(pylon.concrete);
    beam.capped = true;
    beam.Add(-left - leg - 0.2, top - 0.55);
    beam.Add(-left - leg - 0.2, top);
    beam.Add(right + leg + 0.2, top);
    beam.Add(right + leg + 0.2, top - 0.55);
    beam.Add(right - leg - 0.6, top - 1.15);
    beam.Add(-left + leg + 0.6, top - 1.15);
    beam.Add(-left - leg - 0.2, top - 0.55);
    beam.Sweep(at - deep, at + deep);
    SweepBox(path, pylon.band, at - deep - 0.02, at + deep + 0.02, -left + leg + 0.9, right - leg - 0.9, top - 0.72, top - 0.4);
    SweepBox(path, pylon.line, at - deep - 0.035, at + deep + 0.035, -left + leg + 1.1, right - leg - 1.1, top - 0.58, top - 0.54);
    SweepColumn(pylon, path, at, -left, leg, GroundAt(path, at, -left), top - 0.5);
    SweepColumn(pylon, path, at, right, leg, GroundAt(path, at, right), top - 0.5);
    return true;
}

bool SetSpan(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    for (float side = way.foot + way.rim + pylon.thick; side < way.foot + 20; side += 2)
    {
        if (CanStand(way, path, at, side, pylon.thick) && CanStand(way, path, at, -side, pylon.thick))
        {
            SweepHead(path, pylon.concrete, at, 0, side + pylon.thick + 0.3, -way.deep, 1.5, pylon.thick * 0.9);
            SweepColumn(pylon, path, at, side, pylon.thick * 0.8, GroundAt(path, at, side), -way.deep - 1.2);
            SweepColumn(pylon, path, at, -side, pylon.thick * 0.8, GroundAt(path, at, -side), -way.deep - 1.2);
            return true;
        }
    }
    return false;
}

bool SetPylon(Part::Guideway way, Content::Pylon pylon, Curve path, float at)
{
    if (pylon.shape != "side" && CanStand(way, path, at, 0, pylon.shape == "round" ? pylon.thick : 2.2))
    {
        if (pylon.shape == "twin")
        {
            SetTwin(way, pylon, path, at);
        }
        else if (pylon.shape == "fork")
        {
            SetFork(way, pylon, path, at);
        }
        else if (pylon.shape == "blade")
        {
            SetBlade(way, pylon, path, at);
        }
        else if (pylon.shape == "frame")
        {
            SetFrame(way, pylon, path, at);
        }
        else
        {
            SetRound(way, pylon, path, at);
        }
        return true;
    }
    float place = way.foot + way.rim + pylon.thick + 0.25;
    float first = path.Chance(int(at)) < 0.5 ? -1 : 1;
    for (float side = first; way.side_arms && Math::Absolute(side) < 2; side -= first * 2)
    {
        if (CanStand(way, path, at, side * place, pylon.thick) && path.Headroom(at, side * place) > 4)
        {
            SetSide(way, pylon, path, at, side);
            return true;
        }
        if (side != first)
        {
            break;
        }
    }
    return way.kerbside > 0 ? SetPortal(way, pylon, path, at) : SetSpan(way, pylon, path, at);
}

int SpotOf(Part::Guideway way, int index)
{
    return index == 0 ? way.spot_1 : index == 1 ? way.spot_2 : index == 2 ? way.spot_3 : index == 3 ? way.spot_4 : index == 4 ? way.spot_5 : way.spot_6;
}

Content::Pylon ShapeOf(Part::Guideway way, int index)
{
    return index == 0 ? way.shape_1 : index == 1 ? way.shape_2 : index == 2 ? way.shape_3 : index == 3 ? way.shape_4 : index == 4 ? way.shape_5 : way.shape_6;
}

Content::Pylon PylonAt(Part::Guideway way, int number)
{
    for (int index = 0; index < 6; ++index)
    {
        if (SpotOf(way, index) == number)
        {
            return ShapeOf(way, index);
        }
    }
    return way.other.exists && number % 2 == 0 ? way.other : way.pylon;
}

void SetPylons(Part::Guideway way, Curve path)
{
    int   spans = PiecesOf(path, way.span);
    float step  = path.length / spans;
    for (int span = 0; span < spans; ++span)
    {
        Content::Pylon pylon = PylonAt(way, span + 1);
        for (float shift = 0; pylon.exists && shift < step * 0.5; shift = shift > 0 ? -shift : 2 - shift)
        {
            float at = (span + 0.5) * step + shift;
            if (SetPylon(way, pylon, path, at))
            {
                break;
            }
        }
    }
}

void CloseEnd(Part::Guideway way, Curve path, float from, float to)
{
    SweepBox(path, way.concrete, from, to, -way.foot - way.rim * 0.36, way.foot + way.rim * 0.36, -0.2, way.wall - 0.004);
    SweepBox(path, way.stop_lamp, from - 0.015, to + 0.015, -way.foot * 0.8, way.foot * 0.8, way.wall * 0.45, way.wall * 0.6);
}

void BuildGuideway(Part::Guideway way, Curve path)
{
    int     pieces = PiecesOf(path, way.joint);
    float   step   = path.length / pieces;
    float   beside = (way.foot + rib_outer) * 0.5;
    Profile deck   = path.Profile(way.deck);
    deck.along = true;
    deck.Add(-way.foot, 0);
    deck.Add(way.foot, 0);
    deck.Sweep();
    LayStrip(way, path, 0);
    for (int index = 0; index < pieces; ++index)
    {
        float from = index * step;
        float to   = from + step;
        SweepBody(way, path, from + gap * 0.5, to - gap * 0.5, 0);
        SweepBody(way, path, from, Math::Minimum(from + 0.1, to), 0.05);
        SweepBody(way, path, Math::Maximum(to - 0.1, from), to, 0.05);
        if (index > 0)
        {
            path.Lay(way.seam, from,  beside, seam_wide, way.foot - rib_outer, 0, 0.006);
            path.Lay(way.seam, from, -beside, seam_wide, way.foot - rib_outer, 0, 0.006);
        }
        if (step > 3)
        {
            SetLight(way, path, from + step * 0.5, way.foot,  1);
            SetLight(way, path, from + step * 0.5, way.foot, -1);
        }
    }
    Vector3 first  = path.Position(0);
    Vector3 last   = path.Position(path.length);
    bool    closed = Math::Absolute(first.x - last.x) + Math::Absolute(first.z - last.z) < 0.1;
    if (path.arms_at_start == 0 && !closed)
    {
        CloseEnd(way, path, 0, 0.4);
    }
    if (path.arms_at_end == 0 && !closed)
    {
        CloseEnd(way, path, path.length - 0.4, path.length);
    }
    if (way.span > 0 && way.pylon.exists)
    {
        SetPylons(way, path);
    }
    path.LineTunnels(way.seam, way.concrete);
}

void BuildGuideway(Part::Guideway way, Meeting here)
{
    bool hangs = true;
    here.Fill(way.deck);
    for (int index = 0; index < here.arms; ++index)
    {
        Curve line   = here.Corner(index);
        int   pieces = PiecesOf(line, way.joint);
        float step   = line.length / pieces;
        float turn   = Math::Absolute(here.Arm(index).Yaw(0) - here.Arm((index + 1) % here.arms).Yaw(0));
        for (int piece = 0; piece < pieces; ++piece)
        {
            float from   = piece * step;
            float to     = from + step;
            float high   = HeightAt(line, from, way.rim);
            float end    = HeightAt(line, to, way.rim);
            bool  stands = Math::Minimum(high, end) < way.deep + 1.2;
            hangs = hangs && !stands;
            Profile edge = line.Profile(way.concrete);
            AddRightSide(way, edge, 0, high + 0.6, end + 0.6, stands, 0);
            edge.Add(0, stands ? -high - 0.6 : -way.deep, 0, stands ? -end - 0.6 : -way.deep);
            edge.Sweep(from, to);
            if (step > 3)
            {
                SetLight(way, line, from + step * 0.5, 0, 1);
            }
        }
        if (Math::Minimum(turn, 360 - turn) > 75 && (here.arms > 2 || index == 0))
        {
            LayStrip(way, line.Edge(-way.foot), index * 0.008);
        }
    }
    if (hangs)
    {
        here.Fill(way.concrete, -way.deep, true);
    }
}

void PlanTramPlatform(Part::TramPlatform stop, Curve path)
{
    path.width  = stop.width;
    path.margin = stop.landing;
}

bool IsGate(Part::TramPlatform stop, float at)
{
    return at > stop.gate_from && at < stop.gate_to;
}

void RailAlong(Part::TramPlatform stop, Curve path, float from, float to, float side)
{
    if (to - from < 0.3)
    {
        return;
    }
    int posts = Math::Maximum(1, int(Math::Round((to - from) / 1.6)));
    for (int post = 0; post <= posts; ++post)
    {
        float at = from + 0.04 + post * (to - from - 0.08) / posts;
        SweepBox(path, stop.steel, at - 0.035, at + 0.035, side - 0.035, side + 0.035, 0, 1.05);
    }
    SweepBox(path, stop.steel, from, to, side - 0.045, side + 0.045, 1.02, 1.1);
    SweepBox(path, stop.steel, from, to, side - 0.02, side + 0.02, 0.5, 0.55);
    SweepBox(path, stop.line, from, to, side - 0.02, side + 0.02, 0.985, 1.022);
}

void RailAcross(Part::TramPlatform stop, Curve path, float at, float from, float to)
{
    SweepBox(path, stop.steel, at - 0.045, at + 0.045, from, to, 1.02, 1.1);
    SweepBox(path, stop.steel, at - 0.02, at + 0.02, from, to, 0.5, 0.55);
    SweepBox(path, stop.steel, at - 0.035, at + 0.035, from, from + 0.07, 0, 1.05);
}

void BuildTramPlatform(Part::TramPlatform stop, Curve path)
{
    float   half  = stop.width * 0.5;
    float   slab  = -half + stop.lip;
    Profile floor = path.Profile(stop.guide);
    floor.along = true;
    floor.Add(-half, 0);
    floor.Add(-half + 0.4, 0);
    floor.finish = stop.floor;
    floor.Add(half, 0);
    floor.Sweep();
    Profile body = path.Profile(stop.concrete);
    body.capped = true;
    body.Add(half, 0);
    body.Add(half, -0.12);
    body.finish = stop.band;
    body.Add(half, -0.42);
    body.finish = stop.concrete;
    body.Add(half, -0.6);
    body.Add(slab, -0.6);
    body.Add(slab, -0.05);
    body.Add(-half, -0.05);
    body.finish = stop.steel;
    body.Add(-half, 0);
    body.Sweep();
    int braces = Math::Maximum(2, int(Math::Round(path.length / 3.5)));
    for (int brace = 0; brace < braces; ++brace)
    {
        float   at  = (brace + 0.5) * path.length / braces;
        Profile arm = path.Profile(stop.concrete);
        arm.capped = true;
        arm.Add(slab - 0.3, -1.5);
        arm.Add(slab - 0.3, -0.58);
        arm.Add(half - 0.15, -0.58);
        arm.Add(half - 0.15, -0.72);
        arm.Add(slab - 0.3, -1.5);
        arm.Sweep(at - 0.22, at + 0.22);
    }
    RailAlong(stop, path, 0, stop.gate_to > stop.gate_from ? stop.gate_from : path.length, half - 0.06);
    if (stop.gate_to > stop.gate_from)
    {
        RailAlong(stop, path, stop.gate_to, path.length, half - 0.06);
    }
    if (stop.landing > 0 && stop.gate_to > stop.gate_from)
    {
        float   outer = half + stop.landing;
        Profile place = path.Profile(stop.concrete);
        place.capped = true;
        place.Add(outer, 0);
        place.Add(outer, -0.3);
        place.Add(half - 0.05, -0.6);
        place.Sweep(stop.gate_from, stop.gate_to);
        Profile top = path.Profile(stop.floor);
        top.Add(half, 0);
        top.Add(outer, 0);
        top.Sweep(stop.gate_from, stop.gate_to);
        RailAlong(stop, path, stop.gate_from, stop.gate_to, outer - 0.06);
        RailAcross(stop, path, stop.from_end ? stop.gate_from + 0.05 : stop.gate_to - 0.05, half, outer);
    }
    RailAcross(stop, path, 0.06, slab + 0.1, half - 0.06);
    RailAcross(stop, path, path.length - 0.06, slab + 0.1, half - 0.06);
    int   bays = Math::Maximum(1, int(Math::Round((path.length - 2) / 4.5)));
    float roof = stop.roof;
    if (roof <= 0)
    {
        return;
    }
    for (int post = 0; post <= bays; ++post)
    {
        float at = 1 + post * (path.length - 2) / bays;
        if (!IsGate(stop, at))
        {
            SweepBox(path, stop.steel, at - 0.13, at + 0.13, half - 0.5, half - 0.24, 0, roof);
            SweepBox(path, stop.line, at - 0.14, at + 0.14, half - 0.39, half - 0.35, 0.3, roof - 0.3);
        }
        SweepBox(path, stop.steel, at - 0.1, at + 0.1, slab - 0.2, half - 0.1, roof - 0.2, roof + 0.02);
    }
    Profile cover = path.Profile(stop.cover);
    cover.capped = true;
    cover.Add(half + 0.15, roof);
    cover.Add(slab - 0.5, roof);
    cover.finish = stop.line;
    cover.Add(slab - 0.5, roof + 0.05);
    cover.finish = stop.band;
    cover.Add(slab - 0.42, roof + 0.36);
    cover.finish = stop.cover;
    cover.Add(half - 0.3, roof + 0.24);
    cover.finish = stop.band;
    cover.Add(half + 0.15, roof);
    cover.Sweep();
    for (int bay = 0; bay < bays; ++bay)
    {
        float at = 1 + (bay + 0.5) * (path.length - 2) / bays;
        SweepBox(path, stop.light, at - 1.1, at + 1.1, 0.0, 0.16, roof - 0.05, roof + 0.02);
        if (stop.lamp.exists)
        {
            path.Place(stop.lamp, at, 0.08, roof - 0.12);
        }
    }
}
