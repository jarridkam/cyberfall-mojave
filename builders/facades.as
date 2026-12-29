void build_facade(part::facade given, building_wall here)
{
    int   bays    = int(here.width / given.bay);
    float spacing = bays < 1 ? here.width : here.width / bays;
    int   first   = int(here.base / given.floor) + 1;

    for (int level = first; level * given.floor - here.base < here.height - 0.4f; ++level)
    {
        float up = level * given.floor - here.base;
        here.box("cyberfall:steel", 0, up - 0.15f, here.width, 0.3f, 0.35f);

        for (int bay = 0; bay < bays && up + given.floor < here.height; ++bay)
        {
            if (here.chance(level * 64 + bay) < given.lit)
            {
                here.panel(here.chance(level * 64 + bay + 7919) < 0.75f ? "cyberfall:window_warm" : "cyberfall:window_cool", bay * spacing + 0.2f, up + 0.3f, spacing - 0.4f, given.floor - 0.7f);
            }
            if (given.balconies && (level + bay) % 2 == 0)
            {
                here.box("cyberfall:concrete", bay * spacing + 0.2f, up - 0.1f, spacing - 0.4f, 0.2f, 1.1f);
                here.box("cyberfall:steel",    bay * spacing + 0.2f, up + 0.1f, spacing - 0.4f, 1.0f, 0.06f, 1.04f);
            }
        }
    }

    for (int bay = 0; given.fins && bay <= bays; ++bay)
    {
        here.box("cyberfall:steel", bay * spacing - 0.09f, 0, 0.18f, here.height, 0.45f);
    }

    for (int sign = 0; sign < given.signs && here.base < 20; ++sign)
    {
        if (here.chance(100000 + sign) < 0.55f)
        {
            here.box(sign % 2 == 0 ? "cyberfall:neon_pink" : "cyberfall:neon_cyan", 1.5f + here.chance(200000 + sign) * (here.width - 5), 6 + here.chance(300000 + sign) * 10, 1.4f, 7 + here.chance(400000 + sign) * 6, 0.25f, 0.5f);
        }
    }
}
