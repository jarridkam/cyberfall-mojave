#include "salvage.as"

const float announcement = 5;
const float quiet_after  = 60;
const uint  aqua         = 0x1af2d9ff;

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

void DrawAnnouncement()
{
    float  shown  = Math::Minimum(Math::Minimum(announced_for / 0.6, (announcement - announced_for) / 1.2), 1);
    float  u      = Unit();
    float  middle = Ui::width * 0.5;
    float  top    = Ui::height * 0.2;
    Ui::font = "cyberfall:font_name";
    string words = announced.name.upper;
    float  half  = Ui::TextWidth(words) * 0.5 + u * 30;
    float  line  = top + Ui::line_height + u * 6;
    Ui::Rounded(middle - half, top - u * 16, half * 2, Ui::line_height + u * 32, 40, 40, Ui::Faded(0x00000068, shown));
    GlowingCentered(middle, top, words, Ui::Faded(pink, shown));
    Ui::Rectangle(middle - half * shown, line, half * shown - u * 10, 1.5, Ui::Faded(purple, shown * 0.8));
    Ui::Rectangle(middle + u * 10,       line, half * shown - u * 10, 1.5, Ui::Faded(purple, shown * 0.8));
    Ui::Picture("sunset_seal", middle - u * 7, line - u * 7, u * 14, u * 14, Ui::Faded(0xffffffff, shown));
    if (is_discovery)
    {
        Ui::font = "cyberfall:font_page";
        GlowingCentered(middle, top - Ui::line_height - u * 1.5, "YOU DISCOVERED", Ui::Faded(cactus, shown));
    }
}

void Bold(float y, string words, uint colour)
{
    Ui::Text(Ui::width * 0.5 - Ui::TextWidth(words) * 0.5 + 2, y + 2, words, Ui::Faded(0x000000ff, float(colour & 255) / 255 * 0.8));
    Ui::Text(Ui::width * 0.5 - Ui::TextWidth(words) * 0.5, y, words, colour);
}

void DrawPrompt()
{
    if (!player.hands.drawn && !Player::vehicle.exists)
    {
        Ui::Rectangle(Ui::width * 0.5 - 1, Ui::height * 0.5 - 1, 3, 3, 0xffffffc0);
    }
    if (!last_target.exists)
    {
        return;
    }
    float y = Ui::height * 0.74;
    Ui::font = "cyberfall:font_mid";
    Bold(y, last_target.name.upper, last_target.is_private ? pink : aqua);
    for (uint index = 0; index < Offer::count; index++)
    {
        y += Ui::line_height * 1.15;
        Bold(y, (Ui::Key(Offer::Action(index)) + " " + Offer::Text(index)).upper, last_target.is_private ? pink : aqua);
    }
    if (Player::is_watched)
    {
        Bold(y + Ui::line_height * 1.15, "SOMEBODY IS WATCHING", pink_text_dim);
    }
}

uint ColourOf(string words)
{
    return words.Contains("failed") || words.Contains("Failed") || words.Contains("Wanted") || words.Contains("broke") || words.Contains("Needs") ? pink : words.StartsWith("+") || words.Contains("ompleted") || words.StartsWith("Done") || words.Contains("is now") ? green : aqua;
}

void DrawNotices()
{
    Ui::font = "cyberfall:font_page";
    float height = Ui::line_height * 1.3;
    float y      = Ui::height * 0.7 - height * Ui::notice_count;
    for (uint index = 0; index < Ui::notice_count; index++)
    {
        Bold(y, Ui::Notice(index).upper, Ui::Faded(ColourOf(Ui::Notice(index)), float(Math::Clamped(Ui::NoticeSeconds(index) / 0.5, 0, 1))));
        y += height;
    }
}

string EntryName(uint index)
{
    return index == resume ? "CONTINUE" : index == save ? "SAVE" : index == load ? "LOAD" : index == settings ? "SETTINGS" : Game::from_editor ? "BACK TO EDITOR" : "QUIT";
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
    return Ui::height * 0.43;
}

float ListStep()
{
    Ui::font = "cyberfall:font_menu";
    return Ui::line_height * 1.45;
}

int PointedRow()
{
    float row = (Input::pointer_y - ListTop()) / ListStep() - (asks_to_leave ? 1.4 : 0);
    return Input::pointer_x < ListLeft() || Input::pointer_x > ListLeft() + Ui::width * 0.52 || row < 0 ? -1 : int(Math::Floor(row));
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
        ChangeRow(chosen, Input::pointer_x < ListLeft() + Ui::width * 0.35 ? -1 : 1);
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

void DrawTitle(float x, float y)
{
    float  u     = Unit();
    string words = "C Y B E R F A L L";
    Ui::font = "cyberfall:font_title";
    float  width  = Ui::TextWidth(words);
    float  middle = x + width * 0.5;
    float  line   = y + Ui::line_height + u * 6;
    uint   colour = Ui::Faded(pink, clock - Math::Floor(clock / 7) * 7 < 0.12 ? 0.55 : 1);
    for (int side = -1; side <= 1; side += 2)
    {
        Ui::Text(x + side * u * 1.1, y, words, Ui::Faded(colour, 0.12));
        Ui::Text(x, y + side * u * 1.1, words, Ui::Faded(colour, 0.12));
        Ui::Text(x + side * u * 2.2, y, words, Ui::Faded(colour, 0.06));
        Ui::Text(x, y + side * u * 2.2, words, Ui::Faded(colour, 0.06));
        Ui::Line(middle + side * u * 18, line,           middle + side * width * 0.5, line,           1.5, Ui::Faded(purple, 0.8));
        Ui::Line(middle + side * u * 21, line + u * 2.5, middle + side * width * 0.5, line + u * 2.5, 1,   Ui::Faded(purple, 0.3));
        float end = middle + side * width * 0.5;
        Ui::Line(end - u * 2, line, end, line - u * 2, 1.5, purple);
        Ui::Line(end, line - u * 2, end + u * 2, line, 1.5, purple);
        Ui::Line(end + u * 2, line, end, line + u * 2, 1.5, purple);
        Ui::Line(end, line + u * 2, end - u * 2, line, 1.5, purple);
    }
    Ui::Text(x, y, words, colour);
    Ui::Picture("sunset_seal", middle - u * 13, line - u * 13, u * 26, u * 26);
}

void DrawEntry(float y, string words, string beside, bool possible, bool live)
{
    float u    = Unit();
    float x    = ListLeft();
    float step = ListStep();
    float text = y + (step - Ui::line_height) * 0.5;
    if (live)
    {
        Ui::Rectangle(x + u * 13, y + step * 0.12, Ui::width * 0.3, step * 0.76, 0x14330f59);
        Ui::Rectangle(x + u * 13, y + step * 0.12, 2, step * 0.76, cactus);
        Chevrons(x, y + step * 0.3, u * 10, step * 0.4, true);
        Glowing(x + u * 16, text, words, cactus);
    }
    else
    {
        Ui::Text(x + u * 16, text, words, possible ? pink_pale : Ui::Faded(purple_dim, 0.7));
    }
    if (beside != "")
    {
        float after = x + u * 22 + Ui::TextWidth(words);
        Ui::font = "cyberfall:font_small";
        Ui::Text(after, y + (step - Ui::line_height) * 0.5, beside, Ui::Faded(purple_dim, 0.8));
    }
}

void DrawSetting(uint index, float y, bool live)
{
    DrawEntry(y, RowName(index), "", true, live);
    if (page == "")
    {
        return;
    }
    Content::Setting shown = Setting::At(page, index);
    float u      = Unit();
    float step   = ListStep();
    float x      = ListLeft() + Ui::width * 0.3;
    float width  = Ui::width * 0.24;
    float middle = y + step * 0.5;
    float tall   = step * 0.18;
    uint  lights = uint(Math::Round(Setting::Share(shown) * 12));
    uint  arrow  = live ? pink : pink_text_dim;
    float piece  = width * 0.6 / 12;
    Ui::Line(x + u * 4, middle - tall, x, middle, 2, arrow);
    Ui::Line(x, middle, x + u * 4, middle + tall, 2, arrow);
    Ui::Line(x + width - u * 4, middle - tall, x + width, middle, 2, arrow);
    Ui::Line(x + width, middle, x + width - u * 4, middle + tall, 2, arrow);
    for (uint light = 0; light < 12 && shown.on == ""; light++)
    {
        Ui::Rectangle(x + u * 9 + light * piece, middle - tall, piece - u * 1.2, tall * 2, light < lights ? Ui::Faded(Neon(light / 11.0), live ? 1 : 0.7) : Ui::Faded(purple_dim, 0.05));
    }
    Ui::font = "cyberfall:font_page";
    TextRight(x + width - u * 9, middle - Ui::line_height * 0.5, Setting::Shown(shown).upper, live ? pink_pale : pink_text_dim);
}

void DrawSmallHeading(string words)
{
    Ui::font = "cyberfall:font_page";
    Glowing(ListLeft(), ListTop() - Ui::line_height * 1.6, words, purple);
}

void DrawPause()
{
    float  bar  = Ui::height * 0.075;
    float  step = ListStep();
    float  top  = ListTop();
    string help = shows_settings ? KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_left", "base:menu_right") + " CHANGE   " + KeysOf("base:menu_back") + " BACK"
                                 : KeysOf("base:menu_up", "base:menu_down") + " SELECT   " + KeysOf("base:menu_select") + " CONFIRM   " + KeysOf("base:menu_back") + (asks_to_leave ? " BACK" : " CONTINUE");
    Veil(0.35);
    Ui::Picture("edge_shade", 0, 0, Ui::width, Ui::height);
    for (uint slice = 0; slice < 32; slice++)
    {
        Ui::Rectangle(slice * Ui::width * 0.62 / 32, 0, Ui::width * 0.62 / 32, Ui::height, Ui::Faded(0x08040aff, 0.82 * (1 - slice * slice / 1024.0)));
    }
    Ui::Tiled("scan_lines", 0, 0, Ui::width, Ui::height, scan_size);
    Ui::Rectangle(0, 0, Ui::width, bar, 0x000000ff);
    Ui::Rectangle(0, Ui::height - bar, Ui::width, bar, 0x000000ff);
    Ui::Rectangle(0, bar, Ui::width, 1, Ui::Faded(purple, 0.35));
    Ui::Rectangle(0, Ui::height - bar - 1, Ui::width, 1, Ui::Faded(purple, 0.35));
    DrawTitle(ListLeft(), Ui::height * 0.17);
    if (shows_settings)
    {
        DrawSmallHeading(page == "" ? "SETTINGS" : page.upper);
        for (uint index = 0; index < RowTotal(); index++)
        {
            DrawSetting(index, top + index * step, index == chosen);
        }
        DrawEntry(top + RowTotal() * step, "BACK", "", true, chosen == RowTotal());
    }
    else if (asks_to_leave)
    {
        DrawSmallHeading("QUIT");
        Ui::font = "cyberfall:font_menu";
        Ui::Text(ListLeft() + Unit() * 16, top, "LEAVE THE DESERT?", pink_pale);
        DrawEntry(top + step * 1.4, "YES", "", true, answer == 0);
        DrawEntry(top + step * 2.4, "NO", "", true, answer == 1);
    }
    else
    {
        for (uint index = 0; index < entries; index++)
        {
            DrawEntry(top + index * step, EntryName(index), index == load && !Game::has_save ? "NO SAVES" : "", IsPossible(index), index == entry);
        }
    }
    Ui::font = "cyberfall:font_page";
    Ui::Text(ListLeft(), Ui::height - bar * 0.5 - Ui::line_height * 0.5, World::scene.name.upper + "   DAY " + (World::day + 1), purple_dim);
    TextRight(Ui::width - ListLeft(), Ui::height - bar * 0.5 - Ui::line_height * 0.5, help, pink_text_dim);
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
        else if (!Input::menu_open && !Dialogue::is_active && !player.is_down)
        {
            DrawAnnouncement();
        }
    }
    if (!player.is_down && !Input::menu_open && !Dialogue::is_active)
    {
        DrawPrompt();
    }
    DrawNotices();
}
