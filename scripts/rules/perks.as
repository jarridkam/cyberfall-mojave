const int64 most_let_off = 200;
const float near_enough  = 3;

bool OnArrest(Object officer, Object by)
{
    Content::Faction law = Law::KeptBy(officer);
    if (by != player || !Perk::Has("cyberfall:known_face") || !law.exists || officer.is_hostile || Faction::Bounty(law) > most_let_off || Quest::Fact("cyberfall:let_off_day") == int64(World::day))
    {
        return false;
    }
    if (officer.position.DistanceTo(player.position) > near_enough)
    {
        return false;
    }
    officer.StopWalking();
    officer.TurnTo(player);
    Quest::SetFact("cyberfall:let_off_day", World::day);
    Faction::SetBounty(law, 0);
    Ui::Notify(officer.name + ": \"Oh, it's you. Get lost, I saw nothing.\"");
    return true;
}
