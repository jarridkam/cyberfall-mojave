#include "../shared/settings.as"

const uint title_continue = 0;
const uint title_builds   = 1;
const uint title_settings = 2;
const uint title_leave    = 3;
const uint title_entries  = 4;

uint           title_entry    = title_builds;
uint           build          = 0;
bool           is_title_shown = false;
bool           shows_builds   = false;
bool           asks_to_begin  = false;
bool           is_going       = false;
bool           waits_for_kit  = false;
bool           is_scene_open  = false;
uint           quiet_updates  = 0;
uint           settling       = 0;
Sound::Playing title_tune;

Content::QuickStarts Builds()
{
    return Content::QuickStarts("cyberfall:quick_starts");
}

int StackOf(Content::Prototype kind)
{
    for (uint index = 0; index < player.items.size; index++)
    {
        if (player.items[index].prototype == kind)
        {
            return int(index);
        }
    }
    return -1;
}

void OnSceneOpened(Content::Scene scene)
{
    is_scene_open = waits_for_kit;
    settling      = 0;
}

void GiveValues(Content::QuickStart start)
{
    for (int index = 0; index < start.start_value_count; index++)
    {
        if (start.StartValueAt(index).skill.exists)
        {
            Skill::set(start.StartValueAt(index).skill, start.StartValueAt(index).points);
        }
        if (start.StartValueAt(index).attribute.exists)
        {
            Attribute::set(start.StartValueAt(index).attribute, start.StartValueAt(index).points);
        }
    }
    Player::level  = start.level;
    Player::points = start.points;
    for (int index = 0; index < start.start_perk_count; index++)
    {
        Perk::Give(start.StartPerkAt(index).perk);
    }
    Perk::picks = start.picks;
}

void GiveThings(Content::QuickStart start)
{
    for (int index = 0; index < start.start_item_count; index++)
    {
        Content::StartItem given = start.StartItemAt(index);
        player.items.Add(given.item, given.count);
        if (given.key >= 0)
        {
            Inventory::PutOnBelt(uint(StackOf(given.item)), uint(given.key));
        }
        if (given.built_in)
        {
            Implant::BuildIn(uint(StackOf(given.item)));
        }
    }
    player.items.Add(Trade::money, start.money);
    for (int index = 0; index < start.start_item_count; index++)
    {
        if (start.StartItemAt(index).key == 1)
        {
            Inventory::Use(uint(StackOf(start.StartItemAt(index).item)));
        }
    }
}

void GiveVehicle(Content::QuickStart start)
{
    if (!start.vehicle.exists || World::scene != Builds().scene)
    {
        return;
    }
    World::Find("cyberfall:oasis_city/player_car").Remove();
    Object car = World::Spawn(start.vehicle, Vector3(Builds().vehicle_x, World::FloorBelow(Vector3(Builds().vehicle_x, player.position.y + 1, Builds().vehicle_z)), Builds().vehicle_z), Builds().vehicle_yaw);
    if (!car.exists)
    {
        return;
    }
    car.vehicle.owner = player;
    car.vehicle.fuel  = start.vehicle.vehicle.handling.tank * start.fuel;
    if (start.vehicle.lock.exists)
    {
        car.lock.locked = false;
    }
    if (start.vehicle.alarm.exists)
    {
        car.alarm.armed = false;
    }
}

void SettleKit()
{
    if (!is_scene_open || ++settling < 4)
    {
        return;
    }
    waits_for_kit = false;
    is_scene_open = false;
    quiet_updates = 8;
    World::PassHours(Builds().hour - World::hour + (Builds().hour > World::hour ? 0 : 24));
    GiveValues(Builds().QuickStartAt(int(build)));
    GiveThings(Builds().QuickStartAt(int(build)));
    GiveVehicle(Builds().QuickStartAt(int(build)));
}

bool IsTitlePossible(uint index)
{
    return index != title_continue || Game::can_continue;
}

string TitleName(uint index)
{
    return index == title_continue ? "CONTINUE" : index == title_builds ? "QUICK START" : index == title_settings ? "SETTINGS" : "QUIT";
}

void BeginBuild()
{
    Sound::Play("sound:confirm");
    waits_for_kit = true;
    is_going      = true;
    Game::Begin();
}

void AskToBegin()
{
    if (Game::can_continue)
    {
        Sound::Play("sound:confirm");
        asks_to_begin = true;
        answer        = 0;
        return;
    }
    BeginBuild();
}

void AnswerBeginning(uint index)
{
    asks_to_begin = false;
    if (index == 0)
    {
        BeginBuild();
    }
}

void ChooseTitle(uint index)
{
    if (!IsTitlePossible(index) || is_going)
    {
        return;
    }
    title_entry = index;
    Sound::Play("sound:confirm");
    if (index == title_continue)
    {
        is_going = true;
        Game::Continue();
    }
    else if (index == title_builds)
    {
        shows_builds = true;
    }
    else if (index == title_settings)
    {
        OpenSettings();
    }
    else
    {
        AskToLeave();
    }
}

void OnPauseAction(Content::Action action)
{
    if (!Game::at_title)
    {
        return;
    }
    if (HasOptionsOpen())
    {
        OptionAction(action);
        return;
    }
    bool down = action == "base:menu_down";
    bool up   = action == "base:menu_up";
    if (is_going)
    {
        return;
    }
    if (asks_to_begin)
    {
        if (action == "base:menu_select")
        {
            AnswerBeginning(answer);
        }
        else if (action == "base:menu_back")
        {
            asks_to_begin = false;
        }
        else if (down || up || action == "base:menu_left" || action == "base:menu_right")
        {
            answer = 1 - answer;
        }
    }
    else if (shows_builds)
    {
        if (action == "base:menu_back")
        {
            shows_builds = false;
        }
        else if (action == "base:menu_select")
        {
            AskToBegin();
        }
        else if (down || up)
        {
            build = (build + (down ? 1 : uint(Builds().quick_start_count) - 1)) % uint(Builds().quick_start_count);
            Sound::Play("sound:tick");
        }
    }
    else if (action == "base:menu_select")
    {
        ChooseTitle(title_entry);
    }
    else if (down || up)
    {
        do
        {
            title_entry = (title_entry + (down ? 1 : title_entries - 1)) % title_entries;
        }
        while (!IsTitlePossible(title_entry));
        Sound::Play("sound:tick");
    }
}

void TitleFoot(string keys)
{
    float u = Unit();
    Frame(ListLeft() - u * 18, Ui::height * 0.907, Ui::width - (ListLeft() - u * 18) * 2, Ui::height * 0.055);
    Ui::font = "cyberfall:font_small";
    Ui::Text(ListLeft() - u * 8, Ui::height * 0.9345 - Ui::line_height * 0.5, "OASIS", lime);
    Ui::Help(Ui::width - ListLeft() + u * 8 - Ui::TextWidth(keys), Ui::height * 0.9345 - Ui::line_height * 0.5, keys, rose, lime);
}

void DrawFront()
{
    float u    = Unit();
    float left = ListLeft();
    float top  = Ui::height * 0.44;
    float step = Ui::height * 0.082;
    Ui::font = "cyberfall:title_words";
    Ui::Text(left - u * 3, Ui::height * 0.04, "CYBERFALL", rose);
    float line = Ui::height * 0.04 + Ui::line_height * 0.84;
    Ui::Rectangle(left, line, Ui::TextWidth("CYBERFALL") - u * 6, u * 0.8, copper);
    Ui::Rectangle(left, line + u * 2.4, (Ui::TextWidth("CYBERFALL") - u * 6) * 0.4, u * 0.8, lime);
    Ui::font = "cyberfall:heading";
    for (uint index = 0; index < title_entries; index++)
    {
        bool possible = IsTitlePossible(index);
        if (Input::IsOver(left, top + index * step, Ui::height * 0.48, step - u * 5) && possible)
        {
            title_entry = index;
        }
        if (Button(left, top + index * step, Ui::height * 0.48, step - u * 5, TitleName(index), index == title_entry, possible))
        {
            ChooseTitle(index);
            return;
        }
    }
    TitleFoot(KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_select") + " CONFIRM");
}

float SkillBar(float x, float y, float width, string name, double value)
{
    Ui::font = "cyberfall:font_small";
    Ui::Text(x, y, Fitted(name, width * 0.46), cream);
    Bar(x + width * 0.48, y + Ui::line_height * 0.28, width * 0.38, Ui::line_height * 0.5, value / 100, value >= 50 ? lime : amber);
    TextRight(x + width, y, "" + int(value), value >= 50 ? lime : amber);
    return y + Ui::line_height * 1.12;
}

double StartOf(Content::QuickStart start, Content::Skill skill)
{
    for (int index = 0; index < start.start_value_count; index++)
    {
        if (start.StartValueAt(index).skill == skill)
        {
            return start.StartValueAt(index).points;
        }
    }
    return skill.initial;
}

double StartOf(Content::QuickStart start, Content::Attribute attribute)
{
    for (int index = 0; index < start.start_value_count; index++)
    {
        if (start.StartValueAt(index).attribute == attribute)
        {
            return start.StartValueAt(index).points;
        }
    }
    return attribute.initial;
}

void DrawGear(Content::QuickStart start, float x, float y, float width, float bottom)
{
    float u     = Unit();
    float wide  = (width - u * 12) / 4;
    float tall  = wide * 0.62;
    int   shown = 0;
    for (int index = 0; index < start.start_item_count && y + tall <= bottom; index++)
    {
        Content::StartItem given = start.StartItemAt(index);
        float              left  = x + (shown % 4) * (wide + u * 4);
        Box(left, y, wide, tall, Ui::Faded(copper, 0.55));
        ItemPicture(given.item, left + u * 3, y + u * 2, wide - u * 6, tall - u * 4);
        if (given.count > 1)
        {
            Ui::font = "cyberfall:font_small";
            TextRight(left + wide - u * 3, y + tall - Ui::line_height - u, "" + given.count, lime);
        }
        shown++;
        if (shown % 4 == 0)
        {
            y += tall + u * 3;
        }
    }
}

void DrawBuilds()
{
    float              u     = Unit();
    float              x     = ShellLeft();
    float              wide  = ShellWide();
    float              top   = Ui::height * 0.155;
    float              tall  = Ui::height * 0.725;
    float              list  = wide * 0.25;
    float              step  = Ui::height * 0.072;
    Content::QuickStart start = Builds().QuickStartAt(int(build));
    Frame(x, Ui::height * 0.045, wide, Ui::height * 0.09);
    Ui::font = "cyberfall:heading_big";
    Ui::Text(x + u * 12, Ui::height * 0.09 - Ui::line_height * 0.5, "QUICK START", rose);
    Frame(x, top, list, tall);
    for (int index = 0; index < Builds().quick_start_count; index++)
    {
        Ui::font = "cyberfall:heading";
        if (Button(x + u * 7, top + u * 8 + index * step, list - u * 14, step - u * 4, Fitted(Builds().QuickStartAt(index).name.upper, list - u * 20), index == int(build)) && !asks_to_begin)
        {
            build = uint(index);
            Sound::Play("sound:tick");
        }
    }
    float left  = x + list + u * 5;
    float width = wide - list - u * 5;
    Frame(left, top, width, tall);
    left  += u * 11;
    width -= u * 22;
    float y = Head(left, top + u * 8, width, start.name);
    Ui::font = "cyberfall:number_big";
    TextRight(left + width, top + u * 7, "" + start.level, amber);
    float digits = Ui::TextWidth("" + start.level);
    Ui::font = "cyberfall:font_small";
    TextRight(left + width - digits - u * 4, top + u * 9, "LEVEL", amber);
    y = Words(left, y, width, start.about) + u * 5;
    float column = (width - u * 16) / 3;
    float row    = Head(left, y, column * 2 + u * 8, "Skills", lime);
    float lowest = row;
    for (uint index = 0; index < Skill::count; index++)
    {
        bool second = index >= (Skill::count + 1) / 2;
        float place = row + (second ? index - (Skill::count + 1) / 2 : index) * Ui::line_height * 1.12;
        lowest = Math::Maximum(lowest, SkillBar(left + (second ? column + u * 8 : 0), place, column, Skill::Listed(index).name, StartOf(start, Skill::Listed(index))));
    }
    float side = left + (column + u * 8) * 2;
    row = Head(side, y, column, "Attributes", lime);
    for (uint index = 0; index < Attribute::count; index++)
    {
        row = SkillBar(side, row, column, Attribute::Listed(index).name, StartOf(start, Attribute::Listed(index)));
    }
    y = Math::Maximum(lowest, row) + u * 4;
    float gear = Head(left, y, column * 2 + u * 8, "Gear", lime);
    DrawGear(start, left, gear, column * 2 + u * 8, top + tall - u * 6);
    row = Head(side, y, column, "Perks", lime);
    Ui::font = "cyberfall:font_small";
    for (int index = 0; index < start.start_perk_count && row + Ui::line_height * 4.4 < top + tall; index++)
    {
        Ui::Text(side, row, Fitted(start.StartPerkAt(index).perk.name, column), cream);
        row += Ui::line_height * 1.08;
    }
    row = top + tall - u * 9 - Ui::line_height * 2.3;
    Ui::Text(side, row, Fitted(start.vehicle.name, column), amber);
    Ui::Text(side, row + Ui::line_height * 1.1, start.money + " " + Trade::money.name, lime);
    if (asks_to_begin)
    {
        float middle = Ui::width * 0.5;
        float ask    = Ui::height * 0.62;
        Veil(0.55);
        Frame(middle - ask * 0.5, Ui::height * 0.36, ask, Ui::height * 0.25);
        Ui::font = "cyberfall:heading";
        Ui::Text(middle - Ui::TextWidth("START A NEW GAME?") * 0.5, Ui::height * 0.39, "START A NEW GAME?", rose);
        Ui::font = "cyberfall:font_page";
        Ui::Text(middle - Ui::TextWidth("Your last game is replaced when this one is saved.") * 0.5, Ui::height * 0.44, "Your last game is replaced when this one is saved.", cream);
        Ui::font = "cyberfall:heading";
        for (uint index = 0; index < 2; index++)
        {
            float button = middle - ask * 0.45 + index * ask * 0.46;
            if (Input::IsOver(button, Ui::height * 0.51, ask * 0.44, Ui::height * 0.065))
            {
                answer = index;
            }
            if (Button(button, Ui::height * 0.51, ask * 0.44, Ui::height * 0.065, index == 0 ? "START" : "BACK", answer == index))
            {
                AnswerBeginning(index);
                return;
            }
        }
    }
    TitleFoot(KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_select") + " START   " + KeysOf("base:menu_back") + " BACK");
}

void DrawTitle()
{
    if (HasOptionsOpen())
    {
        FollowPointerInOptions();
        DrawOptions();
        return;
    }
    if (!is_title_shown)
    {
        is_title_shown = true;
        is_going       = false;
        title_entry    = Game::can_continue ? title_continue : title_builds;
        title_tune     = Sound::Play("cyberfall:title_tune");
    }
    Veil(shows_builds ? 0.5 : 0.18);
    if (is_going)
    {
        Ui::Rectangle(0, 0, Ui::width, Ui::height, 0x000000ff);
        Ui::font = "cyberfall:heading";
        Ui::Text((Ui::width - Ui::TextWidth("LOADING")) * 0.5, Ui::height * 0.5, "LOADING", amber);
        return;
    }
    if (shows_builds)
    {
        DrawBuilds();
    }
    else
    {
        DrawFront();
    }
}

void LeaveTitle()
{
    if (is_title_shown)
    {
        is_title_shown = false;
        shows_builds   = false;
        is_going       = false;
        title_tune.Stop(2.5);
    }
    if (waits_for_kit)
    {
        SettleKit();
    }
    if (quiet_updates > 0)
    {
        --quiet_updates;
        Ui::ForgetNotices();
    }
}

void OnUpdate(float seconds)
{
    clock += seconds;
    if (Game::at_title)
    {
        DrawTitle();
    }
    else
    {
        LeaveTitle();
    }
}
