Content::Finish GlassFor(BuildingWall here, int seed, float lit, Content::Finish bright, Content::Finish dim, Content::Finish dark)
{
    return here.Chance(seed) < lit ? here.Chance(seed + 40009) < 0.7f ? bright : dim : dark;
}

void AddAdobeStairs(Part::Adobe given, BuildingWall here, float along, float run, int floors, float foot)
{
    const float deep  = 1.25f;
    const int   steps = 14;
    for (int floor = 0; floor < floors; ++floor)
    {
        bool  rises = floor % 2 == 0;
        float lane  = rises ? 0.0f : deep;
        float low   = foot + floor * given.storey;
        for (int stair = 0; stair < steps; ++stair)
        {
            float at = rises ? along + 1.4f + stair * run / steps : along + 1.4f + run - (stair + 1) * run / steps;
            here.Box(given.walls_beside, at, low + stair * given.storey / steps - 0.25f, run / steps, given.storey / steps + 0.25f, deep, lane);
        }
        float end = rises ? along + 1.4f + run : along;
        here.Box(given.walls_beside, end, low + given.storey - 0.3f, 1.4f, 0.3f, deep * 2.0f);
        here.Box(given.trim, end, low + given.storey, 1.4f, 1.0f, 0.12f, deep * 2.0f - 0.12f);
        here.Panel(given.door, end + 0.15f, low + given.storey, 1.0f, 2.1f, 0.04f);
    }
    here.Box(given.trim, along, foot, 0.3f, floors * given.storey, 0.3f, deep * 2.0f - 0.3f);
    here.Box(given.trim, along + run + 2.5f, foot, 0.3f, floors * given.storey, 0.3f, deep * 2.0f - 0.3f);
}

void AddCooler(Part::Adobe given, BuildingWall here, float from, float up)
{
    here.Box(given.cooler, from, up, 0.85f, 0.7f, 0.72f);
    here.Box(given.wood, from + 0.08f, up + 0.1f, 0.69f, 0.5f, 0.02f, 0.71f);
    for (int slat = 0; slat < 4; ++slat)
    {
        here.Box(given.cooler, from + 0.08f, up + 0.14f + slat * 0.12f, 0.69f, 0.055f, 0.04f, 0.72f);
    }
    here.Box(given.wood, from + 0.06f, up - 0.07f, 0.07f, 0.07f, 0.62f);
    here.Box(given.wood, from + 0.72f, up - 0.07f, 0.07f, 0.07f, 0.62f);
}

void BuildAdobe(Part::Adobe given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey     = given.storey;
    bool  grounded  = here.base < 0.5f;
    float ground    = grounded ? -here.base : 0.0f;
    int   floors    = int((here.height - ground) / given.storey + 0.2f);
    bool  climbs    = floors > 1 && floors < 9 && here.width > 17.0f && here.Chance(3) < given.stairs;
    float free_from = climbs ? 8.2f : 0.0f;
    int   bays      = int((here.width - free_from) / given.bay) < 1 ? 1 : int((here.width - free_from) / given.bay);
    float wide      = (here.width - free_from) / bays;
    bool  sells     = grounded && here.width > 9.0f && here.Chance(5) < given.shops;

    if (climbs)
    {
        AddAdobeStairs(given, here, 0.2f, 5.0f, floors, ground);
    }
    if (grounded && here.height > 3.0f)
    {
        here.Box(given.band, 0, 0, here.width, ground + 1.15f, 0.12f);
        here.Box(given.trim, 0, ground + 1.15f, here.width, 0.14f, 0.15f);
    }
    for (int floor = 0; floor < floors; ++floor)
    {
        float up = ground + floor * given.storey;
        for (int bay = 0; bay < bays; ++bay)
        {
            float middle = free_from + (bay + 0.5f) * wide;
            int   seed   = 100 + floor * 71 + bay * 7;
            float pick   = here.Chance(seed);
            if (sells && floor == 0)
            {
                here.Window(given.shop_glass, middle - wide * 0.36f, up + 0.6f, wide * 0.72f, 2.0f, 0.16f);
                here.Box(given.shade, middle - wide * 0.45f, up + 2.85f, wide * 0.9f, 0.16f, 1.7f);
                if (bay % 2 == 0)
                {
                    here.Place(given.lamp, middle, up + 2.7f, 0.9f);
                }
                continue;
            }
            if (grounded && floor == 0 && bay % 3 == 1)
            {
                here.Panel(given.door, middle - 0.6f, up, 1.2f, 2.2f, 0.17f);
                here.Box(given.wood, middle - 0.95f, up + 2.25f, 1.9f, 0.25f, 0.5f);
                continue;
            }
            if (pick < given.blank)
            {
                continue;
            }
            float broad = pick < 0.55f ? 1.3f : wide * 0.55f;
            here.Window(GlassFor(here, seed + 9001, given.lit, given.lit_glass, given.dim_glass, given.glass), middle - broad * 0.5f, up + 1.0f, broad, 1.45f, 0.05f);
            here.Box(given.wood, middle - broad * 0.5f - 0.25f, up + 2.48f, broad + 0.5f, 0.24f, 0.3f);
            here.Box(given.trim, middle - broad * 0.5f - 0.03f, up + 0.98f, 0.08f, 1.5f, 0.1f);
            here.Box(given.trim, middle + broad * 0.5f - 0.05f, up + 0.98f, 0.08f, 1.5f, 0.1f);
            here.Box(given.trim, middle - broad * 0.5f, up + 2.4f, broad, 0.08f, 0.1f);
            for (int bar = 1; bar < int(broad / 0.75f) + 1; ++bar)
            {
                here.Box(given.trim, middle - broad * 0.5f + broad * bar / (int(broad / 0.75f) + 1) - 0.025f, up + 1.0f, 0.05f, 1.42f, 0.08f);
            }
            here.Box(given.walls_beside, middle - broad * 0.5f - 0.15f, up + 0.8f, broad + 0.3f, 0.18f, 0.28f);
            if (floor > 0 && here.Chance(seed + 77) < given.coolers)
            {
                AddCooler(given, here, middle + broad * 0.5f - 0.7f, up + 0.95f);
            }
        }
    }
    int beams = int(here.width / 1.5f);
    for (int beam = 0; here.height > 3.0f && beam < beams; ++beam)
    {
        here.Box(given.wood, (beam + 0.5f) * here.width / beams - 0.11f, here.height - 0.64f, 0.22f, 0.22f, 0.65f);
    }
    here.Box(given.walls_beside, 0, here.height - 0.4f, here.width, 0.4f, 0.16f);
    if (grounded && here.width > 12.0f && here.height > 8.0f && here.Chance(11) < given.buttresses)
    {
        here.Box(given.walls_beside, here.width - 1.6f, 0, 1.6f, here.height * 0.62f, 1.1f);
        here.Box(given.walls_beside, here.width - 1.3f, here.height * 0.62f, 1.3f, here.height * 0.18f, 0.6f);
    }
}

void BuildVilla(Part::Villa given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    here.storey    = given.storey;
    float ground   = here.base < 0.5f ? -here.base : 0.0f;
    int   floors   = int((here.height - ground) / given.storey + 0.2f);
    int   bays     = int(here.width / given.bay) < 1 ? 1 : int(here.width / given.bay);
    float wide     = here.width / bays;
    bool  open     = here.Chance(2) < given.openness;
    for (int floor = 0; floor < floors; ++floor)
    {
        float up = ground + floor * given.storey;
        for (int bay = 0; bay < bays; ++bay)
        {
            float along = bay * wide;
            int   seed  = 50 + floor * 31 + bay * 5;
            if (open || here.Chance(seed) < 0.35f)
            {
                here.Window(GlassFor(here, seed + 71, given.lit, given.lit_glass, given.lit_glass, given.glass), along + 0.25f, up + 0.1f, wide - 0.5f, given.storey - 0.75f, 0.05f);
                here.Box(given.trim, along + wide * 0.5f - 0.04f, up + 0.1f, 0.08f, given.storey - 0.75f, 0.1f);
            }
            else if (here.Chance(seed + 3) < 0.4f)
            {
                for (int slat = 0; slat * 0.4f < wide - 0.8f; ++slat)
                {
                    here.Box(given.wood, along + 0.4f + slat * 0.4f, up, 0.12f, given.storey - 0.6f, 0.3f);
                }
            }
            here.Box(given.walls_beside, along - 0.2f, up, 0.4f, given.storey - 0.4f, 0.35f);
        }
        here.Box(given.roof_edge, 0, up + given.storey - 0.42f, here.width, 0.36f, given.eaves);
        here.Panel(given.light, 0.3f, up + given.storey - 0.5f, here.width - 0.6f, 0.06f, 0.12f);
    }
}

void BuildWorks(Part::Works given, BuildingWall here)
{
    if (here.is_walkway || here.is_plaza)
    {
        return;
    }
    bool  grounded = here.base < 0.5f;
    float ground   = grounded ? -here.base : 0.0f;
    int   bays     = int(here.width / given.bay) < 1 ? 1 : int(here.width / given.bay);
    float wide     = here.width / bays;
    float top      = here.height;
    here.storey    = given.storey;
    if (grounded)
    {
        here.Box(given.foot, 0, 0, here.width, ground + 1.1f, 0.25f);
    }
    for (int bay = 0; bay <= bays; ++bay)
    {
        here.Box(given.trim, bay * wide - 0.25f, 0, 0.5f, top, 0.6f);
    }
    for (int bay = 0; bay < bays; ++bay)
    {
        float along = bay * wide;
        float pick  = here.Chance(200 + bay);
        if (grounded && pick < given.gates && wide > 4.5f && top - ground > 6.0f)
        {
            here.Box(given.line, along + 0.7f, ground, wide - 1.4f, 4.9f, 0.35f);
            here.Panel(given.gate, along + 1.05f, ground, wide - 2.1f, 4.5f, 0.38f);
            here.Box(given.trim, along + 0.5f, ground + 5.0f, wide - 1.0f, 0.2f, 2.4f);
            if (bay % 2 == 0)
            {
                here.Place(given.lamp, along + wide * 0.5f, ground + 4.85f, 1.2f);
            }
        }
        else if (pick < given.gates + 0.25f)
        {
            for (float up = ground + 1.6f; up + 0.6f < top - 3.2f; up += 1.1f)
            {
                here.Box(given.trim, along + 0.6f, up, wide - 1.2f, 0.3f, 0.5f);
            }
        }
        else if (pick < given.gates + 0.42f)
        {
            here.Box(given.pipe, along + wide * 0.35f, 0, 0.45f, top - 0.6f, 0.45f, 0.3f);
            here.Box(given.pipe, along + wide * 0.6f, 0, 0.3f, top * 0.7f, 0.3f, 0.3f);
        }
        if (top - ground > 7.0f)
        {
            here.Window(GlassFor(here, 700 + bay, given.lit, given.lit_glass, given.dim_glass, given.glass), along + 0.5f, top - 2.7f, wide - 1.0f, 1.5f, 0.06f);
        }
        for (float level = ground + 9.0f; level + 5.0f < top - 3.0f; level += 7.0f)
        {
            here.Window(GlassFor(here, int(level) * 31 + bay, given.lit * 0.6f, given.lit_glass, given.dim_glass, given.glass), along + 0.8f, level, wide - 1.6f, 1.6f, 0.06f);
        }
    }
    here.Box(given.line, 0, top - 0.95f, here.width, 0.35f, 0.7f);
    here.Box(given.trim, 0, top - 0.6f, here.width, 0.6f, 0.8f);
}
