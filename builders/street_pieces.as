void BuildRailing(Part::Railing given, Strand path)
{
    path.Tube(given.metal);
    for (int index = 0; index < path.straights; ++index)
    {
        float from  = path.StraightFrom(index);
        float to    = path.StraightTo(index);
        int   posts = Math::Maximum(1, int(Math::Round((to - from) / given.every)));
        path.Beam(given.metal, path.Position(from) - Vector3(0, given.height * 0.47f, 0), path.Position(to) - Vector3(0, given.height * 0.47f, 0), path.thickness * 0.8f, path.thickness * 0.8f, Vector3(0, 1, 0), path.thickness * 0.4f);
        for (int post = 0; post <= posts; ++post)
        {
            Vector3 top = path.Position(from + (to - from) * post / posts);
            path.Beam(given.metal, top, top - Vector3(0, given.height, 0), path.thickness * 1.15f, path.thickness * 1.15f, path.Position(to) - path.Position(from), path.thickness * 0.3f);
            path.Beam(given.foot, top - Vector3(0, given.height - 0.07f, 0), top - Vector3(0, given.height, 0), 0.24f, 0.24f, path.Position(to) - path.Position(from), 0.03f);
        }
    }
}

void BuildLitBollard(Part::LitBollard given, Strand path)
{
    Vector3 foot   = path.Position(0);
    Vector3 ahead  = Vector3(0, 0, 1);
    Vector3 aside  = Vector3(1, 0, 0);
    Vector3 up     = Vector3(0, 1, 0);
    path.Beam(given.stone, foot,             foot + up * 0.14f, 0.62f, 0.62f, ahead, 0.08f);
    path.Beam(given.metal, foot + up * 0.14f, foot + up * 0.5f,  0.5f,  0.5f,  ahead, 0.09f);
    path.Beam(given.metal, foot + up * 0.5f,  foot + up * 0.58f, 0.42f, 0.42f, ahead, 0.06f);
    path.Beam(given.metal, foot + up * 0.58f, foot + up * 1.1f,  0.34f, 0.34f, ahead, 0.06f);
    path.Beam(given.metal, foot + up * 1.1f,  foot + up * 1.22f, 0.44f, 0.44f, ahead, 0.08f);
    for (int side = -1; side <= 1; side += 2)
    {
        path.Beam(given.light, foot + ahead * (side * 0.165f) + up * 0.62f, foot + ahead * (side * 0.165f) + up * 1.06f, 0.18f, 0.03f, ahead);
        path.Beam(given.light, foot + aside * (side * 0.165f) + up * 0.62f, foot + aside * (side * 0.165f) + up * 1.06f, 0.18f, 0.03f, aside);
    }
    path.Place(given.lamp, foot + up * 1.35f);
}

void BuildHousing(Part::Projector given, Strand path, Vector3 lens, Vector3 ahead, Vector3 up, Vector3 facing)
{
    float size = given.size;
    path.Beam(given.metal, lens - ahead * (size * 1.75f), lens - ahead * (size * 0.6f), size,         size,         facing, size * 0.16f);
    path.Beam(given.dark,  lens - ahead * (size * 1.85f), lens - ahead * (size * 1.7f), size * 0.8f,  size * 0.8f,  facing, size * 0.12f);
    path.Beam(given.dark,  lens - ahead * (size * 0.64f), lens - ahead * (size * 0.54f), size * 1.1f, size * 1.1f,  facing, size * 0.18f);
    path.Beam(given.metal, lens - ahead * (size * 0.54f), lens - ahead * 0.02f,         size * 1.02f, size * 1.02f, facing, size * 0.2f);
    path.Beam(given.dark,  lens - ahead * 0.02f,          lens,                         size * 0.86f, size * 0.86f, facing, size * 0.14f);
    path.Beam(given.metal, lens - ahead * 0.02f + up * (size * 0.5f), lens + ahead * (size * 0.42f) + up * (size * 0.44f), size * 0.9f, size * 0.05f, up);
    for (int pane = -1; pane <= 1; ++pane)
    {
        Vector3 middle = lens + ahead * 0.006f + facing * (pane * size * 0.25f);
        path.Face(path.shows, middle - facing * (size * 0.1f) - up * (size * 0.26f), middle + facing * (size * 0.1f) - up * (size * 0.26f), middle + facing * (size * 0.1f) + up * (size * 0.26f), middle - facing * (size * 0.1f) + up * (size * 0.26f), 4, 5);
    }
    for (int side = -1; side <= 1; side += 2)
    {
        Vector3 cheek = facing * (side * size * 0.505f);
        for (int slat = 0; slat < 5; ++slat)
        {
            Vector3 place = lens - ahead * (size * 1.5f) + cheek + up * ((slat - 2) * size * 0.13f);
            path.Beam(given.dark, place, place + ahead * (size * 0.5f), size * 0.07f, 0.02f, facing);
        }
        path.Beam(given.light, lens - ahead * (size * 0.9f)  + cheek - up * (size * 0.26f), lens - ahead * (size * 0.8f)  + cheek - up * (size * 0.26f), size * 0.1f, 0.02f, facing);
        path.Beam(given.light, lens - ahead * (size * 0.76f) + cheek - up * (size * 0.26f), lens - ahead * (size * 0.66f) + cheek - up * (size * 0.26f), size * 0.1f, 0.02f, facing);
    }
}

void ThrowLight(Strand path, Vector3 lens, Vector3 across, Vector3 facing, float opening, Vector3 first, Vector3 last)
{
    for (int side = -1; side <= 1; side += 2)
    {
        Vector3 from = lens + facing * (side * opening * 0.35f);
        path.Face(path.shows, from - across * (opening * 0.3f), from + across * (opening * 0.3f), last, first, 2, 3);
    }
}

void BuildProjector(Part::Projector given, Strand path)
{
    float   middle = path.length * 0.5f;
    float   half   = path.tall * 0.5f;
    float   size   = given.size;
    Vector3 up     = Vector3(0, 1, 0);
    Vector3 facing = path.Away(middle);
    Vector3 across = (path.Position(path.length) - path.Position(0)) * (1 / path.length);
    Vector3 upper  = up * half;
    path.Picture(path.shows, 0, path.length, -half, half, 0.02f, 1);
    path.Place(given.lamp, path.Position(middle) + facing * 0.4f);
    if (given.stands)
    {
        Vector3 lens = path.Position(middle) - up * (half + given.drop);
        path.Beam(given.stone, lens - up * 0.95f, lens - up * 0.85f, 0.95f, 0.8f,  facing, 0.05f);
        path.Beam(given.stone, lens - up * 0.85f, lens - up * 0.2f,  0.8f,  0.62f, facing, 0.09f);
        path.Beam(given.metal, lens - up * 0.2f,  lens - up * 0.02f, 0.7f,  0.54f, facing, 0.07f);
        path.Beam(given.dark,  lens - up * 0.02f, lens,              0.52f, 0.38f, facing, 0.05f);
        for (int slat = 0; slat < 5; ++slat)
        {
            Vector3 place = lens - up * (0.72f - slat * 0.09f) + facing * 0.315f;
            path.Beam(given.dark, place - across * 0.27f, place + across * 0.27f, 0.045f, 0.03f, facing);
        }
        path.Beam(given.light, lens - up * 0.11f + facing * 0.275f - across * 0.26f, lens - up * 0.11f + facing * 0.275f - across * 0.18f, 0.06f, 0.03f, facing);
        path.Beam(given.light, lens - up * 0.11f + facing * 0.275f - across * 0.13f, lens - up * 0.11f + facing * 0.275f - across * 0.05f, 0.06f, 0.03f, facing);
        path.Face(path.shows, lens + up * 0.006f - across * 0.18f + facing * 0.1f, lens + up * 0.006f + across * 0.18f + facing * 0.1f, lens + up * 0.006f + across * 0.18f - facing * 0.1f, lens + up * 0.006f - across * 0.18f - facing * 0.1f, 4, 5);
        ThrowLight(path, lens + up * 0.02f, across, facing, 0.4f, path.Position(0) - upper, path.Position(path.length) - upper);
        return;
    }
    Vector3 lens = path.Position(0) - across * (given.gap + path.tall * 0.25f) - up * (half * 0.25f);
    BuildHousing(given, path, lens, across, up, facing);
    ThrowLight(path, lens, up, facing, size, path.Position(0) - upper, path.Position(0) + upper);
    Vector3 back = lens - across * (size * 1.1f);
    if (given.post > 0)
    {
        path.Beam(given.dark,  back - up * (size * 0.5f),  back - up * (size * 0.68f), size * 0.9f, size * 0.7f, facing, 0.04f);
        path.Beam(given.metal, back - up * (size * 0.68f), back - up * (given.post - 0.4f), size * 0.42f, size * 0.42f, facing, 0.05f);
        for (int side = -1; side <= 1; side += 2)
        {
            path.Beam(given.dark, back - up * (size * 0.68f) + across * (side * size * 0.26f), back - up * (given.post - 0.4f) + across * (side * size * 0.26f), size * 0.12f, size * 0.3f, facing);
        }
        path.Beam(given.metal, back - up * (given.post - 0.4f),  back - up * (given.post - 0.12f), size * 1.0f, size * 1.0f, facing, 0.1f);
        path.Beam(given.dark,  back - up * (given.post - 0.12f), back - up * given.post,           size * 1.3f, size * 1.3f, facing, 0.05f);
        return;
    }
    path.Beam(given.dark, back - facing * given.arm, back - facing * (size * 0.4f), size * 0.4f, size * 0.4f, up, 0.03f);
    path.Beam(given.dark, back - facing * given.arm, back - facing * (given.arm - 0.06f), size * 0.8f, size * 0.95f, up, 0.03f);
}

void BuildMural(Part::Mural given, Strand path)
{
    float half = path.tall * 0.5f;
    path.Picture(path.shows, 0, path.length, -half, half, 0.02f, 1);
}
