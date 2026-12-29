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

object            last_target;
content::location announced;
content::location named_last;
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

void on_start()
{
    ui::shows_notices = true;
}

void on_items_moved(object from, object to, content::prototype prototype, int64 count)
{
    if (to == player && !input::menu_open)
    {
        ui::notify("+" + count + " " + prototype.name);
    }
}

void on_aimed(object target)
{
    last_target = target;
}

void on_quest_changed(content::quest quest, quest::progress progress)
{
    ui::notify((progress == quest::progress::active ? "Quest started: " : progress == quest::progress::succeeded ? "Quest completed: " : "Quest failed: ") + quest.name);
}

void on_objective_changed(content::objective objective, quest::progress progress)
{
    if (progress != quest::progress::unstarted && objective.text != "")
    {
        ui::notify((progress == quest::progress::active ? "New objective: " : progress == quest::progress::succeeded ? "Done: " : "Failed: ") + objective.text);
    }
}

void on_standing_changed(content::faction faction, int64 change, int64 standing)
{
    if (!faction.hidden && faction.name != "" && faction::grade(standing) != faction::grade(standing - change))
    {
        ui::notify(faction.name + ": " + faction::grade(standing));
    }
}

void on_bounty_changed(content::faction faction, int64 change, int64 bounty)
{
    ui::notify(bounty == 0 ? faction.name + ": nothing against you any more" : (change > 0 ? "Wanted by " : "Still wanted by ") + faction.name + ": " + bounty + " " + trade::money.name);
}

void announce(content::location location, bool discovery)
{
    if (is_discovery && announced.exists && announced != location && announced_for < 1)
    {
        ui::notify("You discovered: " + announced.name);
    }
    announced     = location;
    announced_for = 0;
    is_discovery  = discovery;
    named_last    = location;
    since_named   = 0;
}

void on_location_discovered(content::location location)
{
    if (location.name != "")
    {
        announce(location, true);
        sound::play("sound:discovered");
    }
}

void on_location_entered(content::location location)
{
    if (location.name != "" && location.kind.exists && location.kind.every_visit && !(announced.exists && is_discovery) && (location != named_last || since_named > quiet_after))
    {
        announce(location, false);
    }
}

void draw_announcement()
{
    float  shown  = math::minimum(math::minimum(announced_for / 0.6, (announcement - announced_for) / 1.2), 1);
    float  u      = unit();
    float  middle = ui::width * 0.5;
    float  top    = ui::height * 0.2;
    ui::font = "cyberfall:font_name";
    string words = announced.name.upper;
    float  half  = ui::text_width(words) * 0.5 + u * 30;
    float  line  = top + ui::line_height + u * 6;
    ui::rounded(middle - half, top - u * 16, half * 2, ui::line_height + u * 32, 40, 40, ui::faded(0x00000068, shown));
    glowing_centered(middle, top, words, ui::faded(pink, shown));
    ui::rectangle(middle - half * shown, line, half * shown - u * 10, 1.5, ui::faded(purple, shown * 0.8));
    ui::rectangle(middle + u * 10,       line, half * shown - u * 10, 1.5, ui::faded(purple, shown * 0.8));
    ui::picture("sunset_seal", middle - u * 7, line - u * 7, u * 14, u * 14, ui::faded(0xffffffff, shown));
    if (is_discovery)
    {
        ui::font = "cyberfall:font_page";
        glowing_centered(middle, top - ui::line_height - u * 1.5, "YOU DISCOVERED", ui::faded(cactus, shown));
    }
}

void bold(float y, string words, uint colour)
{
    ui::text(ui::width * 0.5 - ui::text_width(words) * 0.5 + 2, y + 2, words, ui::faded(0x000000ff, float(colour & 255) / 255 * 0.8));
    ui::text(ui::width * 0.5 - ui::text_width(words) * 0.5, y, words, colour);
}

void draw_prompt()
{
    if (!player.hands.drawn && !player::vehicle.exists)
    {
        ui::rectangle(ui::width * 0.5 - 1, ui::height * 0.5 - 1, 3, 3, 0xffffffc0);
    }
    if (!last_target.exists)
    {
        return;
    }
    float y = ui::height * 0.74;
    ui::font = "cyberfall:font_mid";
    bold(y, last_target.name.upper, last_target.is_private ? pink : aqua);
    for (uint index = 0; index < offer::count; index++)
    {
        y += ui::line_height * 1.15;
        bold(y, (ui::key(offer::action(index)) + " " + offer::text(index)).upper, last_target.is_private ? pink : aqua);
    }
    if (player::is_watched)
    {
        bold(y + ui::line_height * 1.15, "SOMEBODY IS WATCHING", pink_text_dim);
    }
}

uint colour_of(string words)
{
    return words.contains("failed") || words.contains("Failed") || words.contains("Wanted") || words.contains("broke") || words.contains("Needs") ? pink : words.starts_with("+") || words.contains("ompleted") || words.starts_with("Done") || words.contains("is now") ? green : aqua;
}

void draw_notices()
{
    ui::font = "cyberfall:font_page";
    float height = ui::line_height * 1.3;
    float y      = ui::height * 0.7 - height * ui::notice_count;
    for (uint index = 0; index < ui::notice_count; index++)
    {
        bold(y, ui::notice(index).upper, ui::faded(colour_of(ui::notice(index)), float(math::clamped(ui::notice_seconds(index) / 0.5, 0, 1))));
        y += height;
    }
}

string entry_name(uint index)
{
    return index == resume ? "CONTINUE" : index == save ? "SAVE" : index == load ? "LOAD" : index == settings ? "SETTINGS" : game::from_editor ? "BACK TO EDITOR" : "QUIT";
}

bool is_possible(uint index)
{
    return index != load || game::has_save;
}

uint row_total()
{
    return page == "" ? setting::page_count : setting::count(page);
}

string row_name(uint index)
{
    return page == "" ? setting::page(index).upper : setting::at(page, index).name.upper;
}

void change_row(uint index, int way)
{
    if (page != "")
    {
        setting::step(setting::at(page, index), way);
        return;
    }
    page   = setting::page(index);
    chosen = 0;
}

void choose_entry(uint index)
{
    if (!is_possible(index))
    {
        return;
    }
    sound::play("sound:confirm");
    entry = index;
    if (index == resume)
    {
        game::resume();
    }
    else if (index == save)
    {
        game::save();
    }
    else if (index == load)
    {
        game::load_last();
        game::resume();
    }
    else if (index == settings)
    {
        shows_settings = true;
        page           = "";
        chosen         = 0;
    }
    else if (game::from_editor)
    {
        game::quit();
    }
    else
    {
        asks_to_leave = true;
        answer        = 1;
    }
}

void answer_leaving(uint index)
{
    asks_to_leave = false;
    if (index == 0)
    {
        game::quit();
    }
}

uint next_entry(uint from, bool down)
{
    do
    {
        from = (from + (down ? 1 : entries - 1)) % entries;
    }
    while (!is_possible(from));
    return from;
}

void go_back()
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
    game::resume();
}

float list_left()
{
    return ui::width * 0.075;
}

float list_top()
{
    return ui::height * 0.43;
}

float list_step()
{
    ui::font = "cyberfall:font_menu";
    return ui::line_height * 1.45;
}

int pointed_row()
{
    float row = (input::pointer_y - list_top()) / list_step() - (asks_to_leave ? 1.4 : 0);
    return input::pointer_x < list_left() || input::pointer_x > list_left() + ui::width * 0.52 || row < 0 ? -1 : int(math::floor(row));
}

void click()
{
    int row = pointed_row();
    if (row < 0)
    {
        return;
    }
    if (asks_to_leave && row < 2)
    {
        answer_leaving(uint(row));
    }
    else if (shows_settings && row < int(row_total()))
    {
        chosen = uint(row);
        change_row(chosen, input::pointer_x < list_left() + ui::width * 0.35 ? -1 : 1);
        sound::play("sound:tick");
    }
    else if (shows_settings && row == int(row_total()))
    {
        go_back();
    }
    else if (!shows_settings && !asks_to_leave && row < int(entries))
    {
        choose_entry(uint(row));
    }
}

void on_pause_action(content::action action)
{
    bool down     = action == "base:menu_down";
    bool sideways = action == "base:menu_left" || action == "base:menu_right";
    if (action == "base:menu_back")
    {
        go_back();
    }
    else if (action == "base:menu_click")
    {
        click();
    }
    else if (asks_to_leave && (down || sideways || action == "base:menu_up"))
    {
        answer = 1 - answer;
    }
    else if (asks_to_leave && action == "base:menu_select")
    {
        answer_leaving(answer);
    }
    else if (asks_to_leave)
    {
        return;
    }
    else if (shows_settings && (down || action == "base:menu_up"))
    {
        chosen = (chosen + (down ? 1 : row_total())) % (row_total() + 1);
        sound::play("sound:tick");
    }
    else if (shows_settings && chosen == row_total() && action == "base:menu_select")
    {
        go_back();
    }
    else if (shows_settings && chosen < row_total() && (sideways && page != "" || action == "base:menu_select"))
    {
        change_row(chosen, action == "base:menu_left" ? -1 : 1);
        sound::play("sound:tick");
    }
    else if (!shows_settings && (down || action == "base:menu_up"))
    {
        entry = next_entry(entry, down);
        sound::play("sound:tick");
    }
    else if (!shows_settings && action == "base:menu_select")
    {
        choose_entry(entry);
    }
}

void draw_title(float x, float y)
{
    float  u     = unit();
    string words = "C Y B E R F A L L";
    ui::font = "cyberfall:font_title";
    float  width  = ui::text_width(words);
    float  middle = x + width * 0.5;
    float  line   = y + ui::line_height + u * 6;
    uint   colour = ui::faded(pink, clock - math::floor(clock / 7) * 7 < 0.12 ? 0.55 : 1);
    for (int side = -1; side <= 1; side += 2)
    {
        ui::text(x + side * u * 1.1, y, words, ui::faded(colour, 0.12));
        ui::text(x, y + side * u * 1.1, words, ui::faded(colour, 0.12));
        ui::text(x + side * u * 2.2, y, words, ui::faded(colour, 0.06));
        ui::text(x, y + side * u * 2.2, words, ui::faded(colour, 0.06));
        ui::line(middle + side * u * 18, line,           middle + side * width * 0.5, line,           1.5, ui::faded(purple, 0.8));
        ui::line(middle + side * u * 21, line + u * 2.5, middle + side * width * 0.5, line + u * 2.5, 1,   ui::faded(purple, 0.3));
        float end = middle + side * width * 0.5;
        ui::line(end - u * 2, line, end, line - u * 2, 1.5, purple);
        ui::line(end, line - u * 2, end + u * 2, line, 1.5, purple);
        ui::line(end + u * 2, line, end, line + u * 2, 1.5, purple);
        ui::line(end, line + u * 2, end - u * 2, line, 1.5, purple);
    }
    ui::text(x, y, words, colour);
    ui::picture("sunset_seal", middle - u * 13, line - u * 13, u * 26, u * 26);
}

void draw_entry(float y, string words, string beside, bool possible, bool live)
{
    float u    = unit();
    float x    = list_left();
    float step = list_step();
    float text = y + (step - ui::line_height) * 0.5;
    if (live)
    {
        ui::rectangle(x + u * 13, y + step * 0.12, ui::width * 0.3, step * 0.76, 0x14330f59);
        ui::rectangle(x + u * 13, y + step * 0.12, 2, step * 0.76, cactus);
        chevrons(x, y + step * 0.3, u * 10, step * 0.4, true);
        glowing(x + u * 16, text, words, cactus);
    }
    else
    {
        ui::text(x + u * 16, text, words, possible ? pink_pale : ui::faded(purple_dim, 0.7));
    }
    if (beside != "")
    {
        float after = x + u * 22 + ui::text_width(words);
        ui::font = "cyberfall:font_small";
        ui::text(after, y + (step - ui::line_height) * 0.5, beside, ui::faded(purple_dim, 0.8));
    }
}

void draw_setting(uint index, float y, bool live)
{
    draw_entry(y, row_name(index), "", true, live);
    if (page == "")
    {
        return;
    }
    content::setting shown = setting::at(page, index);
    float u      = unit();
    float step   = list_step();
    float x      = list_left() + ui::width * 0.3;
    float width  = ui::width * 0.24;
    float middle = y + step * 0.5;
    float tall   = step * 0.18;
    uint  lights = uint(math::round(setting::share(shown) * 12));
    uint  arrow  = live ? pink : pink_text_dim;
    float piece  = width * 0.6 / 12;
    ui::line(x + u * 4, middle - tall, x, middle, 2, arrow);
    ui::line(x, middle, x + u * 4, middle + tall, 2, arrow);
    ui::line(x + width - u * 4, middle - tall, x + width, middle, 2, arrow);
    ui::line(x + width, middle, x + width - u * 4, middle + tall, 2, arrow);
    for (uint light = 0; light < 12 && shown.on == ""; light++)
    {
        ui::rectangle(x + u * 9 + light * piece, middle - tall, piece - u * 1.2, tall * 2, light < lights ? ui::faded(neon(light / 11.0), live ? 1 : 0.7) : ui::faded(purple_dim, 0.05));
    }
    ui::font = "cyberfall:font_page";
    text_right(x + width - u * 9, middle - ui::line_height * 0.5, setting::shown(shown).upper, live ? pink_pale : pink_text_dim);
}

void draw_small_heading(string words)
{
    ui::font = "cyberfall:font_page";
    glowing(list_left(), list_top() - ui::line_height * 1.6, words, purple);
}

void draw_pause()
{
    float  bar  = ui::height * 0.075;
    float  step = list_step();
    float  top  = list_top();
    string help = shows_settings ? keys_of("base:menu_up", "base:menu_down") + " SELECT   " + keys_of("base:menu_left", "base:menu_right") + " CHANGE   " + keys_of("base:menu_back") + " BACK"
                                 : keys_of("base:menu_up", "base:menu_down") + " SELECT   " + keys_of("base:menu_select") + " CONFIRM   " + keys_of("base:menu_back") + (asks_to_leave ? " BACK" : " CONTINUE");
    veil(0.35);
    ui::picture("edge_shade", 0, 0, ui::width, ui::height);
    for (uint slice = 0; slice < 32; slice++)
    {
        ui::rectangle(slice * ui::width * 0.62 / 32, 0, ui::width * 0.62 / 32, ui::height, ui::faded(0x08040aff, 0.82 * (1 - slice * slice / 1024.0)));
    }
    ui::tiled("scan_lines", 0, 0, ui::width, ui::height, scan_size);
    ui::rectangle(0, 0, ui::width, bar, 0x000000ff);
    ui::rectangle(0, ui::height - bar, ui::width, bar, 0x000000ff);
    ui::rectangle(0, bar, ui::width, 1, ui::faded(purple, 0.35));
    ui::rectangle(0, ui::height - bar - 1, ui::width, 1, ui::faded(purple, 0.35));
    draw_title(list_left(), ui::height * 0.17);
    if (shows_settings)
    {
        draw_small_heading(page == "" ? "SETTINGS" : page.upper);
        for (uint index = 0; index < row_total(); index++)
        {
            draw_setting(index, top + index * step, index == chosen);
        }
        draw_entry(top + row_total() * step, "BACK", "", true, chosen == row_total());
    }
    else if (asks_to_leave)
    {
        draw_small_heading("QUIT");
        ui::font = "cyberfall:font_menu";
        ui::text(list_left() + unit() * 16, top, "LEAVE THE DESERT?", pink_pale);
        draw_entry(top + step * 1.4, "YES", "", true, answer == 0);
        draw_entry(top + step * 2.4, "NO", "", true, answer == 1);
    }
    else
    {
        for (uint index = 0; index < entries; index++)
        {
            draw_entry(top + index * step, entry_name(index), index == load && !game::has_save ? "NO SAVES" : "", is_possible(index), index == entry);
        }
    }
    ui::font = "cyberfall:font_page";
    ui::text(list_left(), ui::height - bar * 0.5 - ui::line_height * 0.5, world::scene.name.upper + "   DAY " + (world::day + 1), purple_dim);
    text_right(ui::width - list_left(), ui::height - bar * 0.5 - ui::line_height * 0.5, help, pink_text_dim);
}

void follow_pointer()
{
    if (input::pointer_x == last_x && input::pointer_y == last_y)
    {
        return;
    }
    last_x = input::pointer_x;
    last_y = input::pointer_y;
    int row = pointed_row();
    if (row < 0)
    {
        return;
    }
    if (asks_to_leave && row < 2)
    {
        answer = uint(row);
    }
    else if (shows_settings && row <= int(row_total()))
    {
        chosen = uint(row);
    }
    else if (!shows_settings && !asks_to_leave && row < int(entries) && is_possible(uint(row)))
    {
        entry = uint(row);
    }
}

void on_update(float seconds)
{
    clock += seconds;
    if (input::is_paused && !was_paused)
    {
        shows_settings = false;
        asks_to_leave  = false;
        entry          = resume;
        last_x         = input::pointer_x;
        last_y         = input::pointer_y;
    }
    was_paused = input::is_paused;
    if (was_paused)
    {
        follow_pointer();
        draw_pause();
        draw_notices();
        return;
    }
    since_named += seconds;
    if (announced.exists)
    {
        announced_for += seconds;
        if (announced_for >= announcement)
        {
            announced = content::location();
        }
        else if (!input::menu_open && !dialogue::is_active && !player.is_down)
        {
            draw_announcement();
        }
    }
    if (!player.is_down && !input::menu_open && !dialogue::is_active)
    {
        draw_prompt();
    }
    draw_notices();
}
