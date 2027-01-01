int Turned(BuildingWall here, int names, int number)
{
    return (int(here.Chance(4000) * names) + number * (here.Chance(4001) < 0.5 ? 1 : names - 1)) % names;
}

Content::Prototype Picked(Content::ShopWare ware, float chosen)
{
    Content::Prototype first  = ware.shelf_1;
    Content::Prototype second = ware.shelf_2.exists ? ware.shelf_2 : first;
    Content::Prototype third  = ware.shelf_3.exists ? ware.shelf_3 : first;
    return chosen < 0.4 ? first : chosen < 0.72 ? second : third;
}

void AddRoom(Part::CrowdedShop shop, Content::ShopWare ware, BuildingWall here, float from, float width, float top, float face)
{
    here.Panel(ware.room.exists ? ware.room : shop.room, from, 0, width, top, 0.02);
    here.Box(shop.floor, from, 0, width, 0.03, face - 0.3, 0);
    here.Box(shop.frame, from, top - 0.12, width, 0.12, face - 0.3, 0);
    for (int tube = 0; tube < 2; ++tube)
    {
        here.Box(ware.tube.exists ? ware.tube : shop.tube, from + 0.35, top - 0.16, width - 0.7, 0.04, 0.12, 0.55 + tube * 0.75);
    }
    here.Place(shop.lamp, from + width * 0.5, top - 0.25, face * 0.55, 90);
}

void AddShelves(Part::CrowdedShop shop, Content::ShopWare ware, BuildingWall here, int number, float from, float width, float top)
{
    float gap  = Math::Maximum(ware.shelf_gap, 0.35);
    int   rows = Math::Minimum(5, int((top - 0.75) / gap));
    for (float post = 0; post < 2; ++post)
    {
        here.Box(shop.frame, from + post * (width - 0.05), 0, 0.05, 0.4 + rows * gap, 0.42, 0.03);
    }
    for (int row = 0; row < rows; ++row)
    {
        float up   = 0.32 + row * gap;
        int   seed = number * 1000 + row * 100 + 20000;
        here.Box(shop.frame, from, up, width, 0.04, 0.42, 0.03);
        for (float at = from + 0.12; at < from + width - 0.4; ++seed)
        {
            float wide = Math::Maximum(ware.wide, 0.12);
            if (here.Chance(seed) < 0.62)
            {
                here.Place(Picked(ware, here.Chance(seed + 40000)), at + wide * 0.5, up + 0.04 + ware.rise, 0.24, here.Chance(seed + 50000) * 24 - 12);
            }
            else
            {
                here.Box(here.Chance(seed + 60000) < 0.5 ? shop.goods : shop.other_goods, at, up + 0.04, wide * 0.9, gap * (0.35 + here.Chance(seed + 70000) * 0.4), 0.26, 0.08);
            }
            at += wide + 0.05;
        }
    }
}

void AddDisplay(Part::CrowdedShop shop, Content::ShopWare ware, BuildingWall here, int number, float from, float width, float face)
{
    here.Box(shop.walls, from, 0, width, shop.sill, face - 1.25, 0.95);
    here.Box(shop.frame, from, shop.sill - 0.02, width, 0.04, face - 1.25, 0.95);
    float step  = Math::Maximum(ware.wide * 1.7, 0.3);
    int   count = int((width - 0.3) / step);
    for (int place = 0; place < count; ++place)
    {
        if (here.Chance(number * 90 + place + 300) < 0.75)
        {
            here.Place(Picked(ware, here.Chance(number * 90 + place + 400)), from + 0.15 + (place + 0.5) * step, shop.sill + 0.02 + ware.rise, face - 0.62 - here.Chance(number * 90 + place + 500) * 0.2, here.Chance(number * 90 + place + 600) * 40 - 20);
        }
    }
}

void AddWindow(Part::CrowdedShop shop, Content::ShopWare ware, BuildingWall here, int number, float from, float width, float top, float face)
{
    int   panes = Math::Maximum(1, int(Math::Round(width / 1.9)));
    float step  = width / panes;
    here.Box(shop.band_low, from, 0, width, shop.sill, 0.14, face - 0.3);
    here.Box(shop.frame, from, shop.sill, width, 0.08, 0.2, face - 0.3);
    here.Box(shop.glass, from, shop.sill, width, top - shop.sill, 0, face - 0.2);
    here.Box(shop.frame, from, top - 0.1, width, 0.1, 0.16, face - 0.28);
    for (int pane = 0; pane <= panes; ++pane)
    {
        here.Box(shop.frame, from + Math::Minimum(Math::Maximum(pane * step - 0.04, 0), width - 0.08), shop.sill, 0.08, top - shop.sill, 0.16, face - 0.28);
    }
    if (ware.picture.exists)
    {
        float size = Math::Minimum(1.05, step - 0.3);
        int   pane = int(here.Chance(number + 640) * panes);
        here.Box(shop.frame, from + (pane + 0.5) * step - size * 0.5 - 0.03, top - 0.25 - size - 0.03, size + 0.06, size + 0.06, 0.05, face - 0.36);
        here.Picture(ware.picture, from + (pane + 0.5) * step - size * 0.5, top - 0.25 - size, size, size, face - 0.3);
    }
}

void AddDoor(Part::CrowdedShop shop, BuildingWall here, float from, float width, float top, float face)
{
    float high = Math::Minimum(2.2, top - 0.15);
    here.Box(shop.frame, from, 0, 0.09, top, 0.2, face - 0.55);
    here.Box(shop.frame, from + width - 0.09, 0, 0.09, top, 0.2, face - 0.55);
    here.Box(shop.frame, from, high, width, 0.1, 0.2, face - 0.55);
    here.Box(shop.glass, from + 0.09, high + 0.1, width - 0.18, top - high - 0.1, 0, face - 0.45);
    here.Box(shop.glass, from + 0.09, 0.3, width - 0.18, high - 0.3, 0, face - 0.45);
    here.Box(shop.band_low, from + 0.09, 0.04, width - 0.18, 0.3, 0.05, face - 0.47);
    here.Box(shop.frame, from + width - 0.24, 0.8, 0.04, 0.6, 0.07, face - 0.42);
}

void AddShutter(Part::CrowdedShop shop, BuildingWall here, float from, float width, float top, float face)
{
    here.Box(shop.shutter, from, 0, width, top, 0.06, face - 0.34);
    here.Box(shop.frame, from, 0, width, 0.1, 0.1, face - 0.32);
    here.Box(shop.frame, from, top - 0.35, width, 0.35, 0.3, face - 0.34);
}

void AddSign(Part::CrowdedShop shop, Content::ShopName name, BuildingWall here, int number, float from, float width, float top, float face, bool shut)
{
    float            band   = shop.band;
    Content::Finish  board  = name.board.exists ? name.board : shop.board;
    Content::Finish  ink    = name.letters.exists ? name.letters : shop.letters;
    float            stripe = width > 4.2 ? 0.95 : 0;
    float            height = Math::Minimum(band * Math::Minimum(Math::Maximum(name.size, 0.1), 0.8), (width - 0.8 - stripe) / Math::Maximum(Text::Width(name.text, 1, name.font), 0.1));
    float            wide   = Text::Width(name.text, height, name.font);
    bool             left   = here.Chance(number + 910) < 0.5;
    here.Box(board, from + 0.05, top, width - 0.1, band, 0.3, face - 0.02);
    here.Box(shop.frame, from, top + band - 0.03, width, 0.09, 0.4, face - 0.04);
    here.Box(shop.frame, from, top - 0.08, width, 0.1, 0.4, face - 0.04);
    if (!shut)
    {
        here.Box(shop.under_light, from + 0.2, top - 0.1, width - 0.4, 0.03, 0.08, face + 0.2);
    }
    here.Write(ink, name.text, from + (left ? stripe : 0) + (width - stripe - wide) * 0.5, top + (band - height) * 0.5, height, face + 0.28, 0.018, name.font);
    for (int bar = 0; stripe > 0 && bar < 3; ++bar)
    {
        float long = 0.62 - bar * 0.14;
        here.Box(name.rim.exists ? name.rim : ink, left ? from + 0.3 : from + width - 0.3 - long, top + band * 0.5 + 0.16 - bar * 0.16, long, 0.07, 0.018, face + 0.28);
    }
}

void BuildCrowdedShop(Part::CrowdedShop shop, BuildingWall here)
{
    int   shops = Math::Maximum(1, int(Math::Round(here.width / Math::Maximum(shop.shop, 3))));
    float step  = here.width / shops;
    float face  = here.depth;
    float top   = here.height - shop.band - 0.08;
    here.Box(shop.walls, 0, top, here.width, here.height - top, face - 0.04);
    for (int number = 0; number <= shops; ++number)
    {
        float at = Math::Minimum(Math::Maximum(number * step - shop.pillar * 0.5, 0), here.width - shop.pillar);
        here.Box(shop.walls, at, 0, shop.pillar, top, face + 0.05);
        here.Box(shop.band_low, at - 0.02, 0, shop.pillar + 0.04, 0.85, 0.05, face + 0.04);
        here.Box(shop.band_line, at - 0.02, 0.85, shop.pillar + 0.04, 0.12, 0.04, face + 0.04);
    }
    for (int number = 0; number < shops; ++number)
    {
        float             from  = number * step + (number == 0 ? shop.pillar : shop.pillar * 0.5);
        float             width = (number + 1) * step - (number == shops - 1 ? shop.pillar : shop.pillar * 0.5) - from;
        Content::ShopName name  = here.front.ShopNameAt(Turned(here, here.front.shop_name_count, number));
        bool              shut  = here.Chance(number + 70) < shop.shut;
        AddSign(shop, name, here, number, from, width, top + 0.08, face, shut);
        if (shut)
        {
            AddShutter(shop, here, from, width, top, face);
            continue;
        }
        bool  left  = here.Chance(number + 1000) < 0.5;
        float door  = Math::Minimum(shop.door, width * 0.4);
        float pane  = left ? from + door : from;
        AddRoom(shop, name.ware, here, from, width, top, face);
        AddDoor(shop, here, left ? from : from + width - door, door, top, face);
        here.Box(shop.frame, left ? from + door - 0.04 : from + width - door - 0.04, 0, 0.08, top, 0.46, face - 0.56);
        AddWindow(shop, name.ware, here, number, pane, width - door, top, face);
        AddShelves(shop, name.ware, here, number, left ? from + door + 0.1 : from + 0.1, width - door - 0.2, top);
        AddDisplay(shop, name.ware, here, number, pane + 0.1, width - door - 0.2, face);
        here.Place(name.ware.stand, left ? from + door * 0.5 : from + width - door * 0.5, 0.03, 0.45, 0);
        here.Place(name.ware.outside, left ? pane + width - door - 0.55 : pane + 0.55, 0, face + 0.45, 0);
    }
}
