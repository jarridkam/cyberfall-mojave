int64 WageOf(int64 rank)
{
    return rank <= 0 ? 0 : rank == 1 ? 10 : rank == 2 ? 25 : rank == 3 ? 40 : 60;
}

void OnCyberfallPayDay(Object thing, Object by, int64 days)
{
    if (Faction::Rank("cyberfall:praetorians") <= 0)
    {
        return;
    }
    if (Faction::Bounty("cyberfall:police") > 0)
    {
        Ui::Notify("Praetorian West pays no wage while the police want money from you");
        return;
    }
    player.items.Add("base:coin", WageOf(Faction::Rank("cyberfall:praetorians")) * Math::Maximum(days, 1));
    Ui::Notify("Praetorian West paid you " + WageOf(Faction::Rank("cyberfall:praetorians")) * Math::Maximum(days, 1) + " credits");
}

void OnBountyChanged(Content::Faction faction, int64 change)
{
    if (faction == "cyberfall:police" && change > 0 && Faction::Rank("cyberfall:praetorians") > 0)
    {
        Faction::AddStanding("cyberfall:praetorians", -Math::Minimum(Math::Maximum(change / 10, 2), 30));
        Ui::Notify("Praetorian West has heard about your fine");
    }
}
