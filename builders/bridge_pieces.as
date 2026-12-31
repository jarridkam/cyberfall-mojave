void BuildSkyPieces(Part::SkyPieces given, Strand path)
{
    int   count = int(path.length / given.length);
    float first = (path.length - count * given.length) * 0.5f;
    float reach = Math::Minimum(given.collar_length, path.length * 0.5f);

    for (int index = 0; index < count; ++index)
    {
        path.Place(given.piece, path.Level(first + (index + 0.5f) * given.length), path.Yaw(0));
    }
    path.Place(given.collar, path.Level(reach), path.Yaw(0) + 180);
    if (!path.is_jutting)
    {
        path.Place(given.collar, path.Level(path.length - reach), path.Yaw(0));
    }
    int lamps = int(Math::Clamped(Math::Round(path.length / given.lamp_every), 1, 16));
    for (int lamp = 0; lamp < lamps; ++lamp)
    {
        path.Place(given.lamp, path.Level(path.length * (lamp + 0.5f) / lamps, 0, path.tall - 0.3f), path.Yaw(0));
    }
}
