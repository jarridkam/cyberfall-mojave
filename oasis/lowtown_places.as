void OnCyberfallRentDay(Object thing, Object by, int64 days)
{
    if (Quest::Fact("cyberfall:rent_days") <= 0)
    {
        return;
    }
    Quest::SetFact("cyberfall:rent_days", Math::Maximum(Quest::Fact("cyberfall:rent_days") - Math::Maximum(days, 1), 0));
    if (Quest::Fact("cyberfall:rent_days") == 0)
    {
        player.items.Remove("cyberfall:key_low_flat", player.items.Count("cyberfall:key_low_flat"));
        Event::Send("base:lock", World::Find("cyberfall:oasis_city/low_flats_door/flat_door_4_leaf"), player);
        Ui::Notify("The rent for your flat has run out");
    }
    else if (Quest::Fact("cyberfall:rent_days") <= 3)
    {
        Ui::Notify("The rent for your flat is good for " + Quest::Fact("cyberfall:rent_days") + " more days");
    }
}

void OnCyberfallPatched(Object thing)
{
    player.health.lost = 0;
}
