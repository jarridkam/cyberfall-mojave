void OnLocationEntered(Content::Location location)
{
    Object vehicle = Player::vehicle;
    if (location != "cyberfall:sensor_gate" || !vehicle.exists)
    {
        return;
    }
    if (!vehicle.vehicle.stolen)
    {
        Ui::Notify("Gate 03: registration OK");
        return;
    }
    if (!vehicle.vehicle.reported)
    {
        vehicle.vehicle.reported = true;
        Faction::AddBounty("cyberfall:police", vehicle.vehicle.theft_worth);
        Ui::Notify("Gate 03 reported a stolen vehicle");
    }
}
