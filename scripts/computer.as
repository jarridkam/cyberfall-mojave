#include "salvage.as"

const uint  columns       = 2;
const uint  column_lines  = 12;
const uint  line_count    = 24;
const uint  line_width    = 12;
const uint  most_words    = 12;
const uint  fewest_words  = 5;
const uint  shown_answers = 7;

const uint screen = 0x030d06f7;
const uint bright = 0x59ff8cff;
const uint dim    = 0x2e8c4dff;
const uint bar    = 0x59ff8c29;

const string junk    = "!#$%&*+-/:;=?@^_|~,'";
const string opening = "([{<";
const string closing = ")]}>";

bool   hacking   = false;
bool   armed     = false;
bool   was_open  = false;
object target;
double started   = -1;
string memory    = "";
string password  = "";
string answers   = "";
uint   tries     = 0;
uint   chosen    = 0;
uint   turn      = 0;
uint   row       = 0;
uint   top_row   = 0;

int64 SkillNow()
{
    return skill::value(content::skill_rules("base:skills").hacking);
}

double Chance(string salt)
{
    return target.random("hack " + salt + " " + target.computer.shut_until);
}

uint Pick(string salt, uint count)
{
    return math::minimum(uint(Chance(salt) * count), count - 1);
}

uint Likeness(string first, string second)
{
    uint same = 0;
    for (uint index = 0; index < first.length; index++)
    {
        same += first[index] == second[index] ? 1 : 0;
    }
    return same;
}

bool IsLetter(uint8 byte)
{
    return byte >= 65 && byte <= 90;
}

string LineAt(uint line)
{
    return memory.part(line * line_width, line_width);
}

void Write(uint line, uint column, string text)
{
    uint place = line * line_width + column;
    memory = memory.part(0, place) + text + memory.part(place + text.length);
}

string WordIn(uint line)
{
    string text  = LineAt(line);
    uint   first = 0;
    while (first < line_width && !IsLetter(text[first]))
    {
        first++;
    }
    uint last = first;
    while (last < line_width && IsLetter(text[last]))
    {
        last++;
    }
    return text.part(first, last - first);
}

string PairIn(uint line)
{
    string text = LineAt(line);
    for (uint kind = 0; kind < opening.length; kind++)
    {
        int first = text.find(opening.part(kind, 1));
        int last  = first < 0 ? -1 : text.find(closing.part(kind, 1), uint(first));
        if (last > first)
        {
            return text.part(uint(first), last - first + 1);
        }
    }
    return "";
}

string ChoiceIn(uint line)
{
    string word = WordIn(line);
    return word != "" ? word : PairIn(line);
}

string Dots(uint count)
{
    string text = "";
    for (uint index = 0; index < count; index++)
    {
        text += ".";
    }
    return text;
}

void Blank(uint line)
{
    string text = ChoiceIn(line);
    Write(line, uint(LineAt(line).find(text)), Dots(text.length));
}

uint FreeLine(string salt)
{
    uint line = Pick(salt, line_count);
    while (ChoiceIn(line) != "")
    {
        line = (line + 7) % line_count;
    }
    return line;
}

void Place(string text, string salt)
{
    Write(FreeLine(salt), Pick(salt + " column", line_width - text.length + 1), text);
}

string Dud(uint number, uint length)
{
    string best   = "";
    uint   wanted = 1 + number % (length - 2);
    uint   miss   = 99;
    for (uint attempt = 0; attempt < 24; attempt++)
    {
        string word = computer::word(length, Pick("word " + number + " " + attempt, computer::word_count(length)));
        uint   off  = uint(math::absolute(double(Likeness(word, password)) - wanted));
        if (off < miss && word != password && !memory.contains(word))
        {
            best = word;
            miss = off;
        }
    }
    return best;
}

void FillMemory()
{
    int64 level  = target.computer.level;
    uint  length = uint(math::clamped(5 + level / 25, 5, 8));
    uint  words  = uint(math::clamped(fewest_words + (level + 40 - SkillNow()) / 6, fewest_words, most_words));
    memory = "";
    for (uint index = 0; index < line_count * line_width; index++)
    {
        memory += junk.part(Pick("junk " + index, junk.length), 1);
    }
    password = computer::word(length, Pick("password", computer::word_count(length)));
    Place(password, "password line");
    for (uint number = 1; number < words; number++)
    {
        string word = Dud(number, length);
        if (word != "")
        {
            Place(word, "line " + number);
        }
    }
    for (uint number = 0; number < 5; number++)
    {
        uint kind = Pick("pair " + number, opening.length);
        Place(opening.part(kind, 1) + junk.part(Pick("inside " + number, junk.length - 3), 3) + closing.part(kind, 1), "pair line " + number);
    }
}

uint NextChoice(uint from, int step)
{
    uint line = from;
    for (uint count = 0; count < line_count; count++)
    {
        line = (line + line_count + step) % line_count;
        if (ChoiceIn(line) != "")
        {
            return line;
        }
    }
    return from;
}

uint OtherColumn(uint from)
{
    uint wanted = (from + column_lines) % line_count;
    uint first  = wanted / column_lines * column_lines;
    for (uint off = 0; off < column_lines; off++)
    {
        if (wanted >= first + off && ChoiceIn(wanted - off) != "")
        {
            return wanted - off;
        }
        if (wanted + off < first + column_lines && ChoiceIn(wanted + off) != "")
        {
            return wanted + off;
        }
    }
    return from;
}

void Leave()
{
    hacking          = false;
    input::menu_open = false;
}

void Tell(string text)
{
    answers = text + "\n" + answers;
}

uint MostTries()
{
    return uint(math::maximum(content::computer_rules("base:computers").tries + math::round(player::bonus("bonus:password_tries")), 1));
}

bool on_hack(part::computer machine, object actor)
{
    if (actor != player || input::menu_open || computer::word_count(5) == 0)
    {
        return false;
    }
    if (target != machine || started != machine.shut_until || tries == 0)
    {
        target  = machine;
        started = machine.shut_until;
        tries   = MostTries();
        answers = "";
        turn    = 0;
        FillMemory();
        chosen = NextChoice(line_count - 1, 1);
    }
    hacking          = true;
    armed            = false;
    input::menu_open = true;
    return true;
}

void on_scene_opened()
{
    if (hacking)
    {
        Leave();
    }
    tries = 0;
}

void TakeDudAway()
{
    uint line = Pick("dud " + turn, line_count);
    for (uint count = 0; count < line_count; count++)
    {
        string word = WordIn(line);
        if (word != "" && word != password)
        {
            Blank(line);
            Tell("Dud removed");
            return;
        }
        line = (line + 1) % line_count;
    }
    Tell("Nothing happens");
}

void TryChoice()
{
    string choice = ChoiceIn(chosen);
    turn++;
    if (choice == password)
    {
        tries = 0;
        Leave();
        sound::play("sound:confirm");
        event::send("base:hacked", target, player);
        return;
    }
    Blank(chosen);
    if (!IsLetter(choice[0]))
    {
        sound::play("sound:confirm");
        if (Chance("gift " + turn) < 0.25 && tries < MostTries())
        {
            tries = MostTries();
            Tell("Tries refilled");
        }
        else
        {
            TakeDudAway();
        }
    }
    else
    {
        tries--;
        sound::play("sound:refuse");
        Tell(choice + "  " + Likeness(choice, password) + " of " + password.length + " right");
        if (tries == 0)
        {
            Leave();
            event::send("base:shut_out", target, player);
            return;
        }
    }
    chosen = NextChoice(chosen, 1);
}

uint RowCount()
{
    return computer::count + (computer::controls.exists ? 1 : 0);
}

void ChooseRow()
{
    sound::play("sound:confirm");
    if (row < computer::count)
    {
        computer::read(row);
    }
    else if (computer::controls.exists)
    {
        computer::control();
    }
}

void on_action_pressed(content::action action)
{
    bool down = action == "base:menu_down";
    if (hacking && armed)
    {
        if (action == "base:menu_back")
        {
            Leave();
        }
        else if (action == "base:menu_select")
        {
            TryChoice();
        }
        else if (down || action == "base:menu_up")
        {
            chosen = NextChoice(chosen, down ? 1 : -1);
            sound::play("sound:tick");
        }
        else if (action == "base:menu_left" || action == "base:menu_right")
        {
            chosen = OtherColumn(chosen);
            sound::play("sound:tick");
        }
    }
    else if (computer::is_open && was_open && !computer::reading.exists && RowCount() != 0)
    {
        if (action == "base:menu_select")
        {
            ChooseRow();
        }
        else if (down || action == "base:menu_up")
        {
            row = (row + (down ? 1 : RowCount() - 1)) % RowCount();
            sound::play("sound:tick");
        }
    }
}

void DrawScreen(float left, float top, float width, float height, string title, string help)
{
    Veil(0.75);
    FlatPanel(left, top, width, height, screen, dim, 3);
    ui::tiled("scan_lines", left, top, width, height, scan_size);
    Glowing(left + 24, top + 18, title.upper, bright);
    ui::rectangle(left + 24, top + 24 + ui::line_height, width - 48, 1, dim);
    ui::help(left + 24, top + height - 16 - ui::line_height, help.upper, dim, bright);
}

void DrawMemory(float left, float top)
{
    float line_height = ui::line_height + 2;
    float cell        = ui::text_width("0") * 1.1;
    bool  tries_one   = false;
    for (uint line = 0; line < line_count; line++)
    {
        string text   = LineAt(line);
        float  x      = left + (line / column_lines) * (line_width * cell + ui::text_width("000000000"));
        float  y      = top + (line % column_lines) * line_height;
        ui::text(x, y, "" + (4096 + line * 16), dim);
        x += ui::text_width("00000");
        if (ChoiceIn(line) != "" && input::is_over(x, y - 1, line_width * cell, line_height))
        {
            chosen = line;
        }
        if (ChoiceIn(line) != "" && armed && input::is_clicked(x, y - 1, line_width * cell, line_height))
        {
            chosen    = line;
            tries_one = true;
        }
        string choice = line == chosen ? ChoiceIn(line) : "";
        int    marked = choice == "" ? -1 : text.find(choice);
        if (marked >= 0)
        {
            ui::rectangle(x + marked * cell - 1, y - 1, choice.length * cell + 2, line_height, bright);
        }
        for (uint column = 0; column < line_width; column++)
        {
            string letter = text.part(column, 1);
            bool   lit    = marked >= 0 && int(column) >= marked && int(column) < marked + int(choice.length);
            ui::text(x + (column + 0.5) * cell - ui::text_width(letter) * 0.5, y, letter, lit ? screen : IsLetter(text[column]) ? bright : dim);
        }
    }
    if (tries_one)
    {
        TryChoice();
    }
}

void DrawHacking()
{
    ui::font = "cyberfall:font_terminal";
    float cell   = ui::text_width("0") * 1.1;
    float width  = ui::text_width("0") * 78;
    float height = (ui::line_height + 2) * column_lines + ui::line_height * 4 + 90;
    float left   = (ui::width - width) * 0.5;
    float top    = (ui::height - height) * 0.42;
    float body   = top + ui::line_height * 2 + 44;
    DrawScreen(left, top, width, height, target.name + "   password needed", ui::key("base:menu_up") + " " + ui::key("base:menu_down") + " " + ui::key("base:menu_left") + " " + ui::key("base:menu_right") + " choose   " + ui::key("base:menu_select") + " try   " + ui::key("base:menu_back") + " leave");
    string left_over = "TRIES LEFT " + tries;
    ui::text(left + width - 24 - ui::text_width(left_over), top + 18, left_over, tries == 1 ? pink : bright);
    DrawMemory(left + 24, body);
    float  side = left + 24 + columns * (line_width * cell + ui::text_width("000000000")) + 12;
    float  y    = body;
    string rest = answers;
    for (uint shown = 0; shown < shown_answers && rest != ""; shown++)
    {
        int end = rest.find("\n");
        ui::wrapped(side, y, left + width - side - 16, rest.part(0, end), shown == 0 ? bright : dim);
        rest = rest.part(uint(end) + 1);
        y   += ui::line_height * 1.5;
    }
    if (answers == "")
    {
        ui::wrapped(side, body, left + width - side - 16, "One word is the password. A wrong one tells how many letters are in the right place. Brackets may help.", dim);
    }
}

void DrawFiles()
{
    ui::font = "cyberfall:font_terminal";
    float  width  = math::minimum(ui::width * 0.9, ui::height * 1.3);
    float  height = ui::height * 0.76;
    float  left   = (ui::width - width) * 0.5;
    float  top    = ui::height * 0.12;
    float  y      = top + ui::line_height * 2 + 44;
    float  tall   = ui::line_height + 10;
    string name   = computer::thing.computer.files.exists && computer::thing.computer.files.name != "" ? computer::thing.computer.files.name : computer::thing.name;
    content::file open = computer::reading;
    DrawScreen(left, top, width, height, name, (open.exists || RowCount() == 0 ? "" : ui::key("base:menu_up") + " " + ui::key("base:menu_down") + " choose   " + ui::key("base:menu_select") + " open   ") + ui::key("base:menu_back") + (open.exists ? " back" : " leave"));
    if (open.exists)
    {
        ui::text(left + 24, y, open.title, bright);
        y += ui::line_height + 4;
        if (open.from != "")
        {
            ui::text(left + 24, y, "From " + open.from, dim);
            y += ui::line_height;
        }
        ui::wrapped(left + 24, y + 14, width - 48, open.text.replaced("\\n", "\n"), bright);
        return;
    }
    if (RowCount() == 0)
    {
        ui::text(left + 24, y, "Nothing is stored here", dim);
    }
    uint visible = uint((height - (y - top) - ui::line_height - 30) / tall);
    uint first   = FirstRow(top_row, row, RowCount(), visible);
    bool opens   = false;
    top_row = first;
    for (uint index = first; index < RowCount() && index < first + visible; index++)
    {
        bool   is_file = index < computer::count;
        object works   = computer::controls;
        string title   = is_file ? computer::file(index).title : (!works.lock.exists ? "Switch " : works.lock.locked ? "Unlock " : "Lock ") + works.name;
        if (input::is_over(left + 14, y - 4, width - 28, tall))
        {
            row = index;
        }
        if (input::is_clicked(left + 14, y - 4, width - 28, tall))
        {
            row   = index;
            opens = true;
        }
        if (index == row)
        {
            ui::rectangle(left + 14, y - 4, width - 28, tall, bar);
            ui::rectangle(left + 14, y - 4, 2, tall, bright);
        }
        ui::text(left + 24, y, title, index == row ? bright : dim);
        if (is_file)
        {
            string note = computer::is_read(index) ? computer::file(index).from : computer::file(index).from + "  new";
            ui::text(left + width - 24 - ui::text_width(note), y, note, computer::is_read(index) ? dim : bright);
        }
        y += tall;
    }
    if (opens)
    {
        ChooseRow();
    }
}

void on_update(float seconds)
{
    if (hacking && (player.is_down || !target.computer.exists || !target.computer.locked))
    {
        Leave();
    }
    if (computer::is_open && !was_open)
    {
        row     = 0;
        top_row = 0;
    }
    was_open = computer::is_open;
    armed    = hacking;
    if (input::is_paused)
    {
        return;
    }
    if (hacking || was_open)
    {
        TurnWheel();
    }
    if (hacking)
    {
        DrawHacking();
    }
    else if (was_open)
    {
        row = math::minimum(row, math::maximum(int64(RowCount()) - 1, 0));
        DrawFiles();
    }
}
