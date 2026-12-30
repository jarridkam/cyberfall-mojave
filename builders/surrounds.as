void AddFrame(Content::Finish finish, BuildingWall here, float inset, float width, float depth, float ahead = 0)
{
    float wide = here.width - inset * 2;
    float tall = here.height - inset * 2;
    here.Box(finish, inset,                      inset,                       wide,  width,            depth, ahead);
    here.Box(finish, inset,                      here.height - inset - width, wide,  width,            depth, ahead);
    here.Box(finish, inset,                      inset + width,               width, tall - width * 2, depth, ahead);
    here.Box(finish, here.width - inset - width, inset + width,               width, tall - width * 2, depth, ahead);
}

void AddBolts(Content::Finish finish, BuildingWall here, float inset, float ahead)
{
    int across = int(here.width / 1.2f) < 1 ? 1 : int(here.width / 1.2f);
    int upward = int(here.height / 1.2f) < 1 ? 1 : int(here.height / 1.2f);
    for (int bolt = 0; bolt <= across; ++bolt)
    {
        float along = inset + (here.width - inset * 2) * bolt / across - 0.045f;
        here.Box(finish, along, inset - 0.045f,               0.09f, 0.09f, 0.05f, ahead);
        here.Box(finish, along, here.height - inset - 0.045f, 0.09f, 0.09f, 0.05f, ahead);
    }
    for (int bolt = 1; bolt < upward; ++bolt)
    {
        float up = inset + (here.height - inset * 2) * bolt / upward - 0.045f;
        here.Box(finish, inset - 0.045f,              up, 0.09f, 0.09f, 0.05f, ahead);
        here.Box(finish, here.width - inset - 0.045f, up, 0.09f, 0.09f, 0.05f, ahead);
    }
}

void AddShelf(Content::Finish finish, BuildingWall here, float reach)
{
    if (here.thing_up < 0.3f)
    {
        return;
    }
    here.Box(finish, here.thing_along - 0.1f, here.thing_up - 0.12f, here.thing_width + 0.2f, 0.12f, reach);
    for (int side = 0; side < 2; ++side)
    {
        float along = here.thing_along + here.thing_width * (side == 0 ? 0.15f : 0.85f) - 0.07f;
        here.Box(finish, along, here.thing_up - 0.24f, 0.14f, 0.12f, reach * 0.8f);
        here.Box(finish, along, here.thing_up - 0.4f,  0.14f, 0.16f, reach * 0.45f);
    }
}

void AddLines(Content::Finish finish, BuildingWall here, float from, float to)
{
    if (to - from < 0.15f)
    {
        return;
    }
    int lines = int(here.thing_width / 0.5f) < 2 ? 2 : int(here.thing_width / 0.5f);
    for (int line = 0; line < lines && line < 6; ++line)
    {
        here.Box(finish, here.thing_along + here.thing_width * 0.2f + line * 0.16f, from, 0.09f, to - from, 0.1f, 0.05f);
    }
}

void BuildMounting(Part::Mounting given, BuildingWall here)
{
    float right = here.thing_along + here.thing_width;
    float top   = here.thing_up + here.thing_height;
    float shelf = here.thing_depth + 0.12f;
    if (given.style == "bay")
    {
        here.Box(given.dark, 0, 0, here.width, here.height, 0.05f);
        AddFrame(here.second, here, 0, given.frame, given.depth);
        here.Box(here.main, 0, here.height - given.frame, here.width, given.frame * 0.6f, given.depth + 0.35f);
        for (float up = given.frame + 0.1f; up < here.height - given.frame - 0.15f; up += 0.3f)
        {
            if (here.thing_along - given.frame > 0.25f)
            {
                here.Box(here.main, given.frame, up, here.thing_along - given.frame - 0.08f, 0.14f, given.depth * 0.6f);
            }
            if (here.width - right - given.frame > 0.25f)
            {
                here.Box(here.main, right + 0.08f, up, here.width - right - given.frame - 0.08f, 0.14f, given.depth * 0.6f);
            }
        }
        AddShelf(here.second, here, shelf);
        AddLines(here.second, here, top, here.height - given.frame);
        here.Box(given.glow, given.frame + 0.1f, here.height - given.frame - 0.07f, here.width - given.frame * 2 - 0.2f, 0.05f, 0.04f, given.depth * 0.8f);
        return;
    }
    if (given.style == "ribbed")
    {
        here.Box(here.main, 0, 0, here.width, here.height, 0.07f);
        int   ribs    = int(here.width / 0.7f) < 2 ? 2 : int(here.width / 0.7f);
        float spacing = here.width / ribs;
        for (int rib = 0; rib <= ribs; ++rib)
        {
            here.Box(here.second, Math::Minimum(Math::Maximum(rib * spacing - 0.08f, 0.0f), here.width - 0.16f), 0, 0.16f, here.height, given.depth);
        }
        here.Box(here.main, 0, 0,                         here.width, given.frame, given.depth + 0.06f);
        here.Box(here.main, 0, here.height - given.frame, here.width, given.frame, given.depth + 0.06f);
        here.Box(given.dark, here.thing_along - 0.1f, here.thing_up - 0.1f, here.thing_width + 0.2f, here.thing_height + 0.2f, given.depth + 0.02f);
        return;
    }
    if (given.style == "lit")
    {
        here.Box(here.main, 0, 0, here.width, here.height, 0.06f);
        AddFrame(here.second, here, 0,                   given.frame * 0.6f, given.depth);
        AddFrame(given.glow,  here, given.frame * 0.75f, 0.05f,              0.05f, 0.06f);
        AddShelf(here.second, here, shelf);
        return;
    }
    here.Box(here.main, 0, 0, here.width, here.height, 0.1f);
    AddFrame(here.second, here, 0, given.frame, given.depth);
    AddBolts(here.main, here, given.frame * 0.5f, given.depth);
    here.Box(here.second, Math::Maximum(here.thing_along - 0.35f, 0.0f), here.thing_up + here.thing_height * 0.2f, here.thing_width + 0.7f, 0.2f, 0.26f);
    here.Box(here.second, Math::Maximum(here.thing_along - 0.35f, 0.0f), here.thing_up + here.thing_height * 0.7f, here.thing_width + 0.7f, 0.2f, 0.26f);
    AddShelf(here.second, here, shelf);
    AddLines(here.second, here, 0.1f, here.thing_up - 0.4f);
}
