void OnAimed(Part::RentedBed bed)
{
    Offer::Add("base:interact", "base:use", player.items.Count(bed.key) > 0 ? "Sleep until you are rested" : "Not rented, ask at the desk", 6);
}

bool OnUse(Part::RentedBed bed, Object actor)
{
    if (actor != player)
    {
        return false;
    }
    if (player.items.Count(bed.key) > 0 && Message::Show("cyberfall:slept"))
    {
        player.health.lost = 0;
        player.items.Remove(bed.key, bed.keeps ? 0 : 1);
    }
    return true;
}
