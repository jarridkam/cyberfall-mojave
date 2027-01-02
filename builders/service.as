void BuildDoorSign(Part::DoorSign given, Strand path)
{
    float tall  = path.length * 0.68;
    float head  = tall * 0.4;
    float wide  = path.length - 0.07;
    float half  = path.length * 0.5;
    float title = Math::Minimum(head * 0.52, wide / Math::Maximum(Text::Width(given.title, 1, given.font), 0.1));
    float text  = Math::Minimum(tall * 0.16, wide / Math::Maximum(Text::Width(given.text, 1, given.font), 0.1));
    float note  = Math::Minimum(tall * 0.095, wide / Math::Maximum(Text::Width(given.note, 1, given.small_font), 0.1));
    path.Box(given.metal, 0, path.length, 0.008, 0, 0.016, tall, 0.004);
    path.Box(given.plate, 0.012, path.length - 0.012, 0.018, 0.012, 0.006, tall - head - 0.02);
    path.Box(given.band, 0.012, path.length - 0.012, 0.018, tall - head, 0.006, head - 0.012);
    path.Write(given.plate, given.title, half, 0.026, tall - head + (head - title) * 0.5 - 0.006, title, 0.008, given.font);
    path.Write(given.ink, given.text, half, 0.026, (tall - head) * 0.52, text, 0.008, given.font);
    path.Write(given.ink, given.note, half, 0.026, (tall - head) * 0.2, note, 0.008, given.small_font);
    for (int corner = 0; corner < 4; ++corner)
    {
        float at = corner % 2 == 0 ? 0.03 : path.length - 0.03;
        path.Box(given.metal, at - 0.008, at + 0.008, 0.023, corner < 2 ? 0.022 : tall - 0.038, 0.006, 0.016, 0.005);
    }
}


void AddPipe(Content::Finish finish, RoomSide wall, float up, float ahead, float radius)
{
    Band pipe = wall.Band(finish);
    for (int step = 0; step <= 16; ++step)
    {
        pipe.Add(ahead + Math::Cos(step * 22.5 - 90) * radius, up + Math::Sin(step * 22.5 - 90) * radius);
    }
    pipe.Run();
}

void AddBracket(Part::ServiceLook given, RoomSide wall, float along, float high)
{
    if (wall.IsFree(along, high - 0.52, 0.05, 0.5))
    {
        wall.Box(given.metal, along, high - 0.52, 0.05, 0.47, 0.02);
        wall.Box(given.metal, along, high - 0.5, 0.05, 0.03, 0.26);
    }
}

string NameOfDoor(Part::ServiceLook given, int index)
{
    return index == 0 ? given.door_1 : index == 1 ? given.door_2 : index == 2 ? given.door_3 : "";
}

void BuildServiceLook(Part::ServiceLook given, Room here)
{
    for (int index = 0; index < here.wall_count; ++index)
    {
        RoomSide wall = here.Wall(index);
        wall.Box(given.lower, 0, 0, wall.width, given.up, 0.008);
        wall.Box(given.line, 0, given.up, wall.width, 0.06, 0.01);
        if (!wall.is_long)
        {
            continue;
        }
        if (wall.opening_count == 0 || given.pipes_everywhere)
        {
            AddPipe(given.pipe, wall, here.height - 0.2, 0.13, 0.055);
            AddPipe(given.warm_pipe, wall, here.height - 0.36, 0.11, 0.035);
            AddPipe(given.metal, wall, here.height - 0.46, 0.09, 0.014);
            for (float along = 0.5; along < wall.width - 0.3; along += 2.4)
            {
                AddBracket(given, wall, along, here.height);
            }
        }
        for (int opening = 0; opening < wall.opening_count; ++opening)
        {
            string name = NameOfDoor(given, opening);
            if (name.length > 0)
            {
                float middle = (wall.OpeningFrom(opening) + wall.OpeningTo(opening)) * 0.5;
                float wide   = Text::Width(name, 0.2, given.font);
                wall.Box(given.plate, middle - wide * 0.5 - 0.1, wall.OpeningHigh(opening) + 0.12, wide + 0.2, 0.34, 0.02, 0, 0.004);
                wall.Write(given.ink, name, middle - wide * 0.5, wall.OpeningHigh(opening) + 0.19, 0.2, 0.006, 0.02, given.font);
            }
        }
    }
}
