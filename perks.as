const int64 most_let_off = 200;
const float near_enough  = 3;

bool on_arrest(object officer, object by)
{
    content::faction law = law::kept_by(officer);
    if (by != player || !perk::has("cyberfall:known_face") || !law.exists || officer.is_hostile || faction::bounty(law) > most_let_off || quest::fact("cyberfall:let_off_day") == int64(world::day))
    {
        return false;
    }
    if (officer.position.distance_to(player.position) > near_enough)
    {
        return false;
    }
    officer.stop_walking();
    officer.turn_to(player);
    quest::set_fact("cyberfall:let_off_day", world::day);
    faction::set_bounty(law, 0);
    ui::notify(officer.name + ": \"Oh, it's you. Get lost, I saw nothing.\"");
    return true;
}
