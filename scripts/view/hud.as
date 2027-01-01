#include "../shared/oasis.as"

const float announcement = 5;
const float quiet_after  = 60;

const uint resume   = 0;
const uint save     = 1;
const uint load     = 2;
const uint settings = 3;
const uint leave    = 4;
const uint entries  = 5;

Object            last_target;
Content::Location announced;
Content::Location named_last;
float             announced_for = 0;
float             since_named   = 0;
bool              is_discovery  = false;

bool  was_paused     = false;
string page          = "";
bool  shows_settings = false;
bool  asks_to_leave  = false;
uint  entry          = 0;
uint  chosen         = 0;
uint  answer         = 1;
float last_x         = 0;
float last_y         = 0;
bool  has_saved      = false;

void OnStart()
{
    Ui::shows_notices = true;
}

void OnItemsMoved(Object from, Object to, Content::Prototype prototype, int64 count)
{
    if (to == player && !Input::menu_open)
    {
        Ui::Notify("+" + count + " " + prototype.name);
    }
}

void OnAimed(Object target)
{
    last_target = target;
}

void OnQuestChanged(Content::Quest quest, Quest::Progress progress)
{
    Ui::Notify((progress == Quest::Progress::active ? "Quest started: " : progress == Quest::Progress::succeeded ? "Quest completed: " : "Quest failed: ") + Quest::Title(quest));
}

void OnObjectiveChanged(Content::Objective objective, Quest::Progress progress)
{
    if (progress != Quest::Progress::unstarted && Quest::Words(objective) != "")
    {
        Ui::Notify((progress == Quest::Progress::active ? "New objective: " : progress == Quest::Progress::succeeded ? "Done: " : "Failed: ") + Quest::Words(objective));
    }
}

void OnStandingChanged(Content::Faction faction, int64 change, int64 standing)
{
    if (!faction.hidden && faction.name != "" && Faction::Grade(standing) != Faction::Grade(standing - change))
    {
        Ui::Notify(faction.name + ": " + Faction::Grade(standing));
    }
}

void OnRankChanged(Content::Faction faction, int64 change, int64 rank)
{
    if (!faction.hidden && faction.name != "")
    {
        Ui::Notify(rank == 0 ? "You no longer belong to " + faction.name : Faction::RankName(faction, rank) == "" ? "You belong to " + faction.name : faction.name + ": you are " + Faction::RankName(faction, rank) + " now");
    }
}

void OnBountyChanged(Content::Faction faction, int64 change, int64 bounty)
{
    Ui::Notify(bounty == 0 ? faction.name + ": nothing against you any more" : (change > 0 ? "Wanted by " : "Still wanted by ") + faction.name + ": " + bounty + " " + Trade::money.name);
}

void Announce(Content::Location location, bool discovery)
{
    if (is_discovery && announced.exists && announced != location && announced_for < 1)
    {
        Ui::Notify("You discovered: " + announced.name);
    }
    announced     = location;
    announced_for = 0;
    is_discovery  = discovery;
    named_last    = location;
    since_named   = 0;
}

void OnLocationDiscovered(Content::Location location)
{
    if (location.name != "")
    {
        Announce(location, true);
        Sound::Play("sound:discovered");
    }
}

void OnLocationEntered(Content::Location location)
{
    if (location.name != "" && location.kind.exists && location.kind.every_visit && !(announced.exists && is_discovery) && (location != named_last || since_named > quiet_after))
    {
        Announce(location, false);
    }
}

void ChooseAnnouncementFont(string words)
{
    Ui::font = "cyberfall:place_name";
    if (Ui::TextWidth(words) > ThirdWide() * 1.6)
    {
        Ui::font = "cyberfall:heading_big";
    }
    if (Ui::TextWidth(words) > ThirdWide() * 1.6)
    {
        Ui::font = "cyberfall:heading";
    }
}

void DrawAnnouncement()
{
    float  shown  = Math::Minimum(Math::Minimum(announced_for / 0.6, (announcement - announced_for) / 1.2), 1);
    float  u      = Unit();
    float  middle = Ui::width * 0.5;
    float  top    = Ui::height * 0.2;
    string words = announced.name.upper;
    ChooseAnnouncementFont(words);
    float  half  = Ui::TextWidth(words) * 0.5 + u * 30;
    float  line  = top + Ui::line_height + u * 6;
    Ui::Claim(middle - half + u * 24, top, half * 2 - u * 48, Ui::line_height);
    Ui::Rounded(middle - half, top - u * 16, half * 2, Ui::line_height + u * 32, 40, 40, Ui::Faded(0x00000068, shown));
    Ui::Text(middle - Ui::TextWidth(words) * 0.5, top, words, Ui::Faded(rose, shown));
    Ui::Rectangle(middle - half * shown, line, half * shown - u * 10, 1.5, Ui::Faded(copper, shown * 0.8));
    Ui::Rectangle(middle + u * 10,       line, half * shown - u * 10, 1.5, Ui::Faded(copper, shown * 0.8));
    Ui::Picture("sunset_seal", middle - u * 7, line - u * 7, u * 14, u * 14, Ui::Faded(0xffffffff, shown));
    if (is_discovery)
    {
        Ui::font = "cyberfall:heading";
        Ui::Text(middle - Ui::TextWidth("YOU DISCOVERED") * 0.5, top - Ui::line_height - u * 1.5, "YOU DISCOVERED", Ui::Faded(lime, shown));
    }
}

void DrawPrompt()
{
    if (!player.hands.drawn && !Player::vehicle.exists)
    {
        Ui::Rectangle(Ui::width * 0.5 - 1, Ui::height * 0.5 - 1, 3, 3, 0xffffffc0);
    }
    if (!last_target.exists || (last_target.name == "" && Offer::count == 0))
    {
        return;
    }
    float u    = Unit();
    uint  tint = last_target.is_private ? danger : lime;
    Ui::font = "cyberfall:font_mid";
    string name = Fitted(last_target.name, ThirdWide() - u * 24);
    float wide = Ui::TextWidth(name);
    for (uint index = 0; index < Offer::count; index++)
    {
        wide = Math::Maximum(wide, Ui::TextWidth((Ui::Key(Offer::Action(index)) + " ").upper + Offer::Text(index)));
    }
    float step = Ui::line_height * 1.25;
    float tall = step * (1 + Offer::count + (Player::is_watched ? 1 : 0)) + u * 7;
    float x    = (Ui::width - wide) * 0.5;
    float y    = Ui::height * 0.66;
    Chip(x - u * 9, y, wide + u * 18, tall);
    y += u * 4;
    Ui::Text((Ui::width - Ui::TextWidth(name)) * 0.5, y, name, last_target.is_private ? danger : rose);
    for (uint index = 0; index < Offer::count; index++)
    {
        y += step;
        string key = (Ui::Key(Offer::Action(index)) + " ").upper;
        float  row = (Ui::width - Ui::TextWidth(key + Offer::Text(index))) * 0.5;
        Ui::Text(row, y, key, cream);
        Ui::Text(row + Ui::TextWidth(key), y, Offer::Text(index), tint);
    }
    if (Player::is_watched)
    {
        Ui::font = "cyberfall:font_small";
        Ui::Text((Ui::width - Ui::TextWidth("SOMEBODY IS WATCHING")) * 0.5, y + step, "SOMEBODY IS WATCHING", amber);
    }
}

string FirstOpen(Content::Quest quest)
{
    for (uint index = 0; index < Quest::ObjectiveCount(quest); index++)
    {
        if (Quest::ProgressOf(Quest::Objective(quest, index)) == Quest::Progress::active && Quest::Words(Quest::Objective(quest, index)) != "")
        {
            return Quest::Words(Quest::Objective(quest, index));
        }
    }
    return "";
}

void DrawFollowed()
{
    if (!Quest::followed.exists)
    {
        return;
    }
    float  u     = Unit();
    float  width = Math::Minimum(Ui::width * 0.235, Ui::height * 0.44);
    float  x     = Ui::width * 0.978 - width;
    float  y     = Ui::height * 0.03;
    string words = FirstOpen(Quest::followed);
    Ui::font = "cyberfall:font_small";
    float  size  = Ui::line_height * 0.95;
    float  said  = words == "" ? 0 : Ui::WrappedHeight(width - size - u * 17, words) + u * 2;
    Ui::font = "cyberfall:font_page";
    y = Ui::NextBelow(x, y, width, said + Ui::line_height + u * 9);
    Chip(x, y, width, said + Ui::line_height + u * 9);
    Tick(x + u * 6, y + u * 5, size, amber, false, false);
    Ui::Text(x + size + u * 11, y + u * 4, Fitted(Quest::Title(Quest::followed).upper, width - size - u * 17), rose);
    y += Ui::line_height + u * 6;
    Ui::font = "cyberfall:font_small";
    Ui::Wrapped(x + size + u * 11, y, width - size - u * 17, words, lime);
}

uint ColourOf(string words)
{
    return words.Contains("failed") || words.Contains("Failed") || words.Contains("Wanted") || words.Contains("broke") || words.Contains("Needs") ? danger : words.StartsWith("+") || words.Contains("ompleted") || words.StartsWith("Done") || words.Contains("is now") ? lime : cream;
}

float Bullet(float x, float y, uint colour, float shown)
{
    float size = Math::Floor(Ui::line_height * 0.5);
    float top  = Math::Floor(y + (Ui::line_height - size) * 0.5);
    float core = Math::Floor(size * 0.3);
    float rim  = Math::Maximum(1, Math::Floor(size * 0.14));
    Ui::Rectangle(x - 1, top - 1, size + 2, size + 2, Ui::Faded(0x000000ff, shown * 0.6));
    Ui::Outline(x, top, size, size, 0, rim, Ui::Faded(colour, shown));
    Ui::Rectangle(x + core, top + core, size - core * 2, size - core * 2, Ui::Faded(colour, shown));
    return size + Unit() * 4;
}

void DrawNotices()
{
    float u    = Unit();
    float y    = Ui::height * 0.03;
    bool  busy = IsBusy();
    Ui::font = "cyberfall:font_page";
    float x = busy ? ThirdWide() + u * 6 : Ui::width * 0.022;
    for (uint index = busy && Ui::notice_count > 1 ? Ui::notice_count - 1 : 0; index < Ui::notice_count; index++)
    {
        string words = Ui::Notice(index);
        float  shown = Math::Clamped(Ui::NoticeSeconds(index) / 0.5, 0, 1);
        float  room  = busy ? ThirdWide() - u * 12 : Math::Minimum(ThirdWide(), x + Ui::RoomRight(x, y, Ui::line_height)) - u * 6 - x;
        float  mark  = Math::Floor(Ui::line_height * 0.5) + u * 4;
        float  wide  = Math::Minimum(Ui::TextWidth(words), room - mark) + mark;
        float  left  = busy ? (Ui::width - wide) * 0.5 : x;
        float  row   = busy ? Ui::height * 0.004 : y;
        float  tall  = Plain(left + Bullet(left, row, ColourOf(words) == cream ? amber : ColourOf(words), shown), row, room - mark, words, ColourOf(words), shown);
        Ui::Claim(left, row, wide, tall);
        y += tall + u * 3;
    }
}

string EntryName(uint index)
{
    return index == resume ? "RESUME" : index == save ? "SAVE" : index == load ? "LOAD" : index == settings ? "SETTINGS" : Game::from_editor ? "BACK TO EDITOR" : "QUIT";
}

bool IsPossible(uint index)
{
    return index != load || Game::has_save;
}

uint RowTotal()
{
    return page == "" ? Setting::page_count : Setting::Count(page);
}

string RowName(uint index)
{
    return page == "" ? Setting::Page(index).upper : Setting::At(page, index).name.upper;
}

void ChangeRow(uint index, int way)
{
    if (page != "")
    {
        Setting::Step(Setting::At(page, index), way);
        return;
    }
    page   = Setting::Page(index);
    chosen = 0;
}

void ChooseEntry(uint index)
{
    if (!IsPossible(index))
    {
        return;
    }
    Sound::Play("sound:confirm");
    entry = index;
    if (index == resume)
    {
        Game::Resume();
    }
    else if (index == save)
    {
        Game::Save();
        has_saved = true;
    }
    else if (index == load)
    {
        Game::LoadLast();
        Game::Resume();
    }
    else if (index == settings)
    {
        shows_settings = true;
        page           = "";
        chosen         = 0;
    }
    else if (Game::from_editor)
    {
        Game::Quit();
    }
    else
    {
        asks_to_leave = true;
        answer        = 1;
    }
}

void AnswerLeaving(uint index)
{
    asks_to_leave = false;
    if (index == 0)
    {
        Game::Quit();
    }
}

uint NextEntry(uint from, bool down)
{
    do
    {
        from = (from + (down ? 1 : entries - 1)) % entries;
    }
    while (!IsPossible(from));
    return from;
}

void GoBack()
{
    if (shows_settings && page != "")
    {
        page   = "";
        chosen = 0;
        return;
    }
    if (shows_settings || asks_to_leave)
    {
        shows_settings = false;
        asks_to_leave  = false;
        return;
    }
    Game::Resume();
}

float ListLeft()
{
    return Ui::width * 0.075;
}

float ListTop()
{
    return Ui::height * 0.23;
}

float ListWide()
{
    return shows_settings && page != "" ? Math::Minimum(Ui::width * 0.6, Ui::height * 1.05) : Math::Minimum(Ui::width * 0.28, Ui::height * 0.48);
}

float ListStep()
{
    return shows_settings && page != "" ? Ui::height * 0.062 : Ui::height * 0.082;
}

int PointedRow()
{
    float row = (Input::pointer_y - ListTop()) / ListStep() - (asks_to_leave ? 1 : 0);
    return Input::pointer_x < ListLeft() || Input::pointer_x > ListLeft() + ListWide() || row < 0 ? -1 : int(Math::Floor(row));
}

void Click()
{
    int row = PointedRow();
    if (row < 0)
    {
        return;
    }
    if (asks_to_leave && row < 2)
    {
        AnswerLeaving(uint(row));
    }
    else if (shows_settings && row < int(RowTotal()))
    {
        chosen = uint(row);
        ChangeRow(chosen, Input::pointer_x < ListLeft() + ListWide() * 0.7 ? -1 : 1);
        Sound::Play("sound:tick");
    }
    else if (shows_settings && row == int(RowTotal()))
    {
        GoBack();
    }
    else if (!shows_settings && !asks_to_leave && row < int(entries))
    {
        ChooseEntry(uint(row));
    }
}

void OnPauseAction(Content::Action action)
{
    bool down     = action == "base:menu_down";
    bool sideways = action == "base:menu_left" || action == "base:menu_right";
    if (action == "base:menu_back")
    {
        GoBack();
    }
    else if (action == "base:menu_click")
    {
        Click();
    }
    else if (asks_to_leave && (down || sideways || action == "base:menu_up"))
    {
        answer = 1 - answer;
    }
    else if (asks_to_leave && action == "base:menu_select")
    {
        AnswerLeaving(answer);
    }
    else if (asks_to_leave)
    {
        return;
    }
    else if (shows_settings && (down || action == "base:menu_up"))
    {
        chosen = (chosen + (down ? 1 : RowTotal())) % (RowTotal() + 1);
        Sound::Play("sound:tick");
    }
    else if (shows_settings && chosen == RowTotal() && action == "base:menu_select")
    {
        GoBack();
    }
    else if (shows_settings && chosen < RowTotal() && (sideways && page != "" || action == "base:menu_select"))
    {
        ChangeRow(chosen, action == "base:menu_left" ? -1 : 1);
        Sound::Play("sound:tick");
    }
    else if (!shows_settings && (down || action == "base:menu_up"))
    {
        entry = NextEntry(entry, down);
        Sound::Play("sound:tick");
    }
    else if (!shows_settings && action == "base:menu_select")
    {
        ChooseEntry(entry);
    }
}

void DrawEntry(float y, string words, bool possible, bool live)
{
    float u    = Unit();
    float tall = ListStep() - u * 5;
    Ui::font = "cyberfall:heading";
    Ui::Cut(ListLeft(), y, ListWide(), tall, u * 3, live && possible ? lime : espresso_low);
    Ui::Outline(ListLeft(), y, ListWide(), tall, u * 3, Hair() * 1.3, !possible ? switched_off : live ? lime : copper);
    Ui::Text(ListLeft() + u * 9, y + (tall - Ui::line_height) * 0.5, words, !possible ? switched_off : live ? ink : 0xe2b8e6ff);
}

void DrawSetting(uint index, float y, bool live)
{
    Content::Setting shown  = Setting::At(page, index);
    float            u      = Unit();
    float            tall   = ListStep() - u * 2;
    float            width  = ListWide() * 0.46;
    float            x      = ListLeft() + ListWide() - width;
    float            middle = y + tall * 0.5;
    Ui::font = "cyberfall:font_mid";
    if (live)
    {
        Ui::Cut(ListLeft(), y, ListWide(), tall, u * 2, cyan_deep);
        Ui::Outline(ListLeft(), y, ListWide(), tall, u * 2, Hair() * 1.2, cyan);
    }
    Ui::Text(ListLeft() + u * 6, middle - Ui::line_height * 0.5, Fitted(RowName(index), ListWide() - width - u * 10), live ? 0xffffffff : cream);
    for (int side = -1; side <= 1; side += 2)
    {
        float tip = side < 0 ? x + u * 3 : x + width - u * 7;
        Ui::Line(tip - side * u * 3, middle - u * 4, tip, middle, Hair() * 1.6, live ? cyan : copper);
        Ui::Line(tip, middle, tip - side * u * 3, middle + u * 4, Hair() * 1.6, live ? cyan : copper);
    }
    if (shown.on == "")
    {
        Bar(x + u * 11, middle - u * 3.5, width * 0.52, u * 7, Setting::Share(shown), live ? cyan : lime);
    }
    TextRight(x + width - u * 14, middle - Ui::line_height * 0.5, Setting::Shown(shown).upper, live ? cyan : lime);
}

string TimeShown()
{
    return (World::hour < 10 ? "0" : "") + int(World::hour) + ":" + (World::hour - int(World::hour) < 10.0 / 60 ? "0" : "") + int((World::hour - int(World::hour)) * 60);
}

void DrawSaveStatus()
{
    float             u     = Unit();
    float             x     = ListLeft() + ListWide() + u * 18;
    float             width = ListWide();
    float             tall  = Ui::height * 0.33;
    Content::Location place = PlaceNow();
    Box(x, ListTop() - u * 8, width, tall);
    float row = Head(x + u * 8, ListTop() - u * 2, width - u * 16, "Save status") + u * 2;
    row = Words(x + u * 8, row, width - u * 16, "Now:", lime);
    row = Words(x + u * 8, row, width - u * 16, "Day " + (World::day + 1)) + u * 5;
    Ui::font = "cyberfall:number_big";
    Digits(x + width - u * 9, row - Ui::line_height - u * 4, TimeShown(), amber);
    row = Words(x + u * 8, row, width - u * 16, "Location:", lime);
    row = Words(x + u * 8, row, width - u * 16, place.exists ? place.name : World::scene.name) + u * 6;
    Ui::Rectangle(x + u * 8, row, width - u * 16, 1, Ui::Faded(copper, 0.5));
    row += u * 5;
    Icon(has_saved || Game::has_save ? "check" : "info", x + u * 7, row, u * 10, has_saved ? lime : amber);
    Words(x + u * 20, row + u * 0.5, width - u * 28, has_saved ? "Game saved" : Game::has_save ? "There is a save to load" : "Nothing saved yet", has_saved ? lime : amber);
}

void DrawPause()
{
    float  u     = Unit();
    float  step  = ListStep();
    float  top   = ListTop();
    float  shown = shows_settings ? RowTotal() + 1 : asks_to_leave ? 3 : entries;
    string help  = shows_settings ? KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_left", "base:menu_right") + " CHANGE   " + KeysOf("base:menu_back") + " BACK"
                                  : KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_select") + " CONFIRM   " + KeysOf("base:menu_back") + (asks_to_leave ? " BACK" : " RESUME");
    Veil(0.6);
    Frame(ListLeft() - u * 14, top - u * 14, ListWide() + u * 28, step * shown + u * 24);
    Frame(ListLeft() - u * 18, Ui::height * 0.08, Math::Minimum(Ui::width * 0.36, Ui::height * 0.62), Ui::height * 0.1);
    for (uint bar = 0; bar < 2; bar++)
    {
        Ui::Rectangle(ListLeft() - u * 6 + bar * u * 5, Ui::height * 0.08 + u * 13, u * 2.6, Ui::height * 0.1 - u * 26, rose);
    }
    Ui::font = "cyberfall:heading_big";
    Ui::Text(ListLeft() + u * 10, Ui::height * 0.13 - Ui::line_height * 0.5, shows_settings ? (page == "" ? "SETTINGS" : "SETTINGS / " + page.upper) : asks_to_leave ? "QUIT" : "PAUSE / OPTIONS", rose);
    if (shows_settings)
    {
        for (uint index = 0; index < RowTotal(); index++)
        {
            if (page == "")
            {
                DrawEntry(top + index * step, RowName(index), true, index == chosen);
            }
            else
            {
                DrawSetting(index, top + index * step, index == chosen);
            }
        }
        DrawEntry(top + RowTotal() * step, "BACK", true, chosen == RowTotal());
    }
    else if (asks_to_leave)
    {
        Ui::font = "cyberfall:font_mid";
        Ui::Text(ListLeft() + u * 4, top + (step - u * 5 - Ui::line_height) * 0.5, "Leave the game?", cream);
        DrawEntry(top + step, "YES", true, answer == 0);
        DrawEntry(top + step * 2, "NO", true, answer == 1);
    }
    else
    {
        for (uint index = 0; index < entries; index++)
        {
            DrawEntry(top + index * step, EntryName(index), IsPossible(index), index == entry);
        }
        DrawSaveStatus();
    }
    Frame(ListLeft() - u * 18, Ui::height * 0.907, Ui::width - (ListLeft() - u * 18) * 2, Ui::height * 0.055);
    Ui::font = "cyberfall:font_small";
    Ui::Text(ListLeft() - u * 8, Ui::height * 0.9345 - Ui::line_height * 0.5, "CYBERFALL", lime);
    TextRight(Ui::width - ListLeft() + u * 8, Ui::height * 0.9345 - Ui::line_height * 0.5, help, rose);
}

void FollowPointer()
{
    if (Input::pointer_x == last_x && Input::pointer_y == last_y)
    {
        return;
    }
    last_x = Input::pointer_x;
    last_y = Input::pointer_y;
    int row = PointedRow();
    if (row < 0)
    {
        return;
    }
    if (asks_to_leave && row < 2)
    {
        answer = uint(row);
    }
    else if (shows_settings && row <= int(RowTotal()))
    {
        chosen = uint(row);
    }
    else if (!shows_settings && !asks_to_leave && row < int(entries) && IsPossible(uint(row)))
    {
        entry = uint(row);
    }
}

void OnUpdate(float seconds)
{
    clock += seconds;
    if (Input::is_paused && !was_paused)
    {
        shows_settings = false;
        asks_to_leave  = false;
        entry          = resume;
        has_saved      = false;
        last_x         = Input::pointer_x;
        last_y         = Input::pointer_y;
    }
    was_paused = Input::is_paused;
    if (was_paused)
    {
        FollowPointer();
        DrawPause();
        DrawNotices();
        return;
    }
    since_named += seconds;
    if (announced.exists)
    {
        announced_for += seconds;
        if (announced_for >= announcement)
        {
            announced = Content::Location();
        }
        else if (!IsBusy())
        {
            DrawAnnouncement();
        }
    }
    if (!IsBusy())
    {
        DrawPrompt();
        DrawFollowed();
    }
    DrawNotices();
}
