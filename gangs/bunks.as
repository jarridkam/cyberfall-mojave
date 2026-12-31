bool IsOpenToPlayer(Part::Bunk bunk)
{
    return !bunk.faction.exists || Faction::Rank(bunk.faction) >= bunk.from_rank;
}

void OnAimed(Part::Bunk bunk)
{
    Offer::Add("base:interact", "base:use", IsOpenToPlayer(bunk) ? "Sleep" : "Not your bed", 6);
}

bool OnUse(Part::Bunk bunk, Object actor)
{
    if (actor != player)
    {
        return false;
    }
    if (IsOpenToPlayer(bunk) && Message::Show("cyberfall:slept"))
    {
        player.health.lost = 0;
    }
    return true;
}
