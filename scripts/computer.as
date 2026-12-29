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
Object target;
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
    return Skill::Value(Content::SkillRules("base:skills").hacking);
}

double Chance(string salt)
{
    return target.Random("hack " + salt + " " + target.computer.shut_until);
}

uint Pick(string salt, uint count)
{
    return Math::Minimum(uint(Chance(salt) * count), count - 1);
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
    return memory.Part(line * line_width, line_width);
}

void Write(uint line, uint column, string text)
{
    uint place = line * line_width + column;
    memory = memory.Part(0, place) + text + memory.Part(place + text.length);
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
    return text.Part(first, last - first);
}

string PairIn(uint line)
{
    string text = LineAt(line);
    for (uint kind = 0; kind < opening.length; kind++)
    {
        int first = text.Find(opening.Part(kind, 1));
        int last  = first < 0 ? -1 : text.Find(closing.Part(kind, 1), uint(first));
        if (last > first)
        {
            return text.Part(uint(first), last - first + 1);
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
    Write(line, uint(LineAt(line).Find(text)), Dots(text.length));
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
        string word = Computer::Word(length, Pick("word " + number + " " + attempt, Computer::WordCount(length)));
        uint   off  = uint(Math::Absolute(double(Likeness(word, password)) - wanted));
        if (off < miss && word != password && !memory.Contains(word))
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
    uint  length = uint(Math::Clamped(5 + level / 25, 5, 8));
    uint  words  = uint(Math::Clamped(fewest_words + (level + 40 - SkillNow()) / 6, fewest_words, most_words));
    memory = "";
    for (uint index = 0; index < line_count * line_width; index++)
    {
        memory += junk.Part(Pick("junk " + index, junk.length), 1);
    }
    password = Computer::Word(length, Pick("password", Computer::WordCount(length)));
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
        Place(opening.Part(kind, 1) + junk.Part(Pick("inside " + number, junk.length - 3), 3) + closing.Part(kind, 1), "pair line " + number);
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
    Input::menu_open = false;
}

void Tell(string text)
{
    answers = text + "\n" + answers;
}

uint MostTries()
{
    return uint(Math::Maximum(Content::ComputerRules("base:computers").tries + Math::Round(Player::Bonus("bonus:password_tries")), 1));
}

bool OnHack(Part::Computer machine, Object actor)
{
    if (actor != player || Input::menu_open || Computer::WordCount(5) == 0)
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
    Input::menu_open = true;
    return true;
}

void OnSceneOpened()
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
        Sound::Play("sound:confirm");
        Event::Send("base:hacked", target, player);
        return;
    }
    Blank(chosen);
    if (!IsLetter(choice[0]))
    {
        Sound::Play("sound:confirm");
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
        Sound::Play("sound:refuse");
        Tell(choice + "  " + Likeness(choice, password) + " of " + password.length + " right");
        if (tries == 0)
        {
            Leave();
            Event::Send("base:shut_out", target, player);
            return;
        }
    }
    chosen = NextChoice(chosen, 1);
}

uint RowCount()
{
    return Computer::count + (Computer::controls.exists ? 1 : 0);
}

void ChooseRow()
{
    Sound::Play("sound:confirm");
    if (row < Computer::count)
    {
        Computer::Read(row);
    }
    else if (Computer::controls.exists)
    {
        Computer::Control();
    }
}

void OnActionPressed(Content::Action action)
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
            Sound::Play("sound:tick");
        }
        else if (action == "base:menu_left" || action == "base:menu_right")
        {
            chosen = OtherColumn(chosen);
            Sound::Play("sound:tick");
        }
    }
    else if (Computer::is_open && was_open && !Computer::reading.exists && RowCount() != 0)
    {
        if (action == "base:menu_select")
        {
            ChooseRow();
        }
        else if (down || action == "base:menu_up")
        {
            row = (row + (down ? 1 : RowCount() - 1)) % RowCount();
            Sound::Play("sound:tick");
        }
    }
}

void DrawScreen(float left, float top, float width, float height, string title, string help)
{
    Veil(0.75);
    FlatPanel(left, top, width, height, screen, dim, 3);
    Ui::Tiled("scan_lines", left, top, width, height, scan_size);
    Glowing(left + 24, top + 18, title.upper, bright);
    Ui::Rectangle(left + 24, top + 24 + Ui::line_height, width - 48, 1, dim);
    Ui::Help(left + 24, top + height - 16 - Ui::line_height, help.upper, dim, bright);
}

void DrawMemory(float left, float top)
{
    float line_height = Ui::line_height + 2;
    float cell        = Ui::TextWidth("0") * 1.1;
    bool  tries_one   = false;
    for (uint line = 0; line < line_count; line++)
    {
        string text   = LineAt(line);
        float  x      = left + (line / column_lines) * (line_width * cell + Ui::TextWidth("000000000"));
        float  y      = top + (line % column_lines) * line_height;
        Ui::Text(x, y, "" + (4096 + line * 16), dim);
        x += Ui::TextWidth("00000");
        if (ChoiceIn(line) != "" && Input::IsOver(x, y - 1, line_width * cell, line_height))
        {
            chosen = line;
        }
        if (ChoiceIn(line) != "" && armed && Input::IsClicked(x, y - 1, line_width * cell, line_height))
        {
            chosen    = line;
            tries_one = true;
        }
        string choice = line == chosen ? ChoiceIn(line) : "";
        int    marked = choice == "" ? -1 : text.Find(choice);
        if (marked >= 0)
        {
            Ui::Rectangle(x + marked * cell - 1, y - 1, choice.length * cell + 2, line_height, bright);
        }
        for (uint column = 0; column < line_width; column++)
        {
            string letter = text.Part(column, 1);
            bool   lit    = marked >= 0 && int(column) >= marked && int(column) < marked + int(choice.length);
            Ui::Text(x + (column + 0.5) * cell - Ui::TextWidth(letter) * 0.5, y, letter, lit ? screen : IsLetter(text[column]) ? bright : dim);
        }
    }
    if (tries_one)
    {
        TryChoice();
    }
}

void DrawHacking()
{
    Ui::font = "cyberfall:font_terminal";
    float cell   = Ui::TextWidth("0") * 1.1;
    float width  = Ui::TextWidth("0") * 78;
    float height = (Ui::line_height + 2) * column_lines + Ui::line_height * 4 + 90;
    float left   = (Ui::width - width) * 0.5;
    float top    = (Ui::height - height) * 0.42;
    float body   = top + Ui::line_height * 2 + 44;
    DrawScreen(left, top, width, height, target.name + "   password needed", Ui::Key("base:menu_up") + " " + Ui::Key("base:menu_down") + " " + Ui::Key("base:menu_left") + " " + Ui::Key("base:menu_right") + " choose   " + Ui::Key("base:menu_select") + " try   " + Ui::Key("base:menu_back") + " leave");
    string left_over = "TRIES LEFT " + tries;
    Ui::Text(left + width - 24 - Ui::TextWidth(left_over), top + 18, left_over, tries == 1 ? pink : bright);
    DrawMemory(left + 24, body);
    float  side = left + 24 + columns * (line_width * cell + Ui::TextWidth("000000000")) + 12;
    float  y    = body;
    string rest = answers;
    for (uint shown = 0; shown < shown_answers && rest != ""; shown++)
    {
        int end = rest.Find("\n");
        Ui::Wrapped(side, y, left + width - side - 16, rest.Part(0, end), shown == 0 ? bright : dim);
        rest = rest.Part(uint(end) + 1);
        y   += Ui::line_height * 1.5;
    }
    if (answers == "")
    {
        Ui::Wrapped(side, body, left + width - side - 16, "One word is the password. A wrong one tells how many letters are in the right place. Brackets may help.", dim);
    }
}

void DrawFiles()
{
    Ui::font = "cyberfall:font_terminal";
    float  width  = Math::Minimum(Ui::width * 0.9, Ui::height * 1.3);
    float  height = Ui::height * 0.76;
    float  left   = (Ui::width - width) * 0.5;
    float  top    = Ui::height * 0.12;
    float  y      = top + Ui::line_height * 2 + 44;
    float  tall   = Ui::line_height + 10;
    string name   = Computer::thing.computer.files.exists && Computer::thing.computer.files.name != "" ? Computer::thing.computer.files.name : Computer::thing.name;
    Content::File open = Computer::reading;
    DrawScreen(left, top, width, height, name, (open.exists || RowCount() == 0 ? "" : Ui::Key("base:menu_up") + " " + Ui::Key("base:menu_down") + " choose   " + Ui::Key("base:menu_select") + " open   ") + Ui::Key("base:menu_back") + (open.exists ? " back" : " leave"));
    if (open.exists)
    {
        Ui::Text(left + 24, y, open.title, bright);
        y += Ui::line_height + 4;
        if (open.from != "")
        {
            Ui::Text(left + 24, y, "From " + open.from, dim);
            y += Ui::line_height;
        }
        Ui::Wrapped(left + 24, y + 14, width - 48, open.text.Replaced("\\n", "\n"), bright);
        return;
    }
    if (RowCount() == 0)
    {
        Ui::Text(left + 24, y, "Nothing is stored here", dim);
    }
    uint visible = uint((height - (y - top) - Ui::line_height - 30) / tall);
    uint first   = FirstRow(top_row, row, RowCount(), visible);
    bool opens   = false;
    top_row = first;
    for (uint index = first; index < RowCount() && index < first + visible; index++)
    {
        bool   is_file = index < Computer::count;
        Object works   = Computer::controls;
        string title   = is_file ? Computer::File(index).title : (!works.lock.exists ? "Switch " : works.lock.locked ? "Unlock " : "Lock ") + works.name;
        if (Input::IsOver(left + 14, y - 4, width - 28, tall))
        {
            row = index;
        }
        if (Input::IsClicked(left + 14, y - 4, width - 28, tall))
        {
            row   = index;
            opens = true;
        }
        if (index == row)
        {
            Ui::Rectangle(left + 14, y - 4, width - 28, tall, bar);
            Ui::Rectangle(left + 14, y - 4, 2, tall, bright);
        }
        Ui::Text(left + 24, y, title, index == row ? bright : dim);
        if (is_file)
        {
            string note = Computer::IsRead(index) ? Computer::File(index).from : Computer::File(index).from + "  new";
            Ui::Text(left + width - 24 - Ui::TextWidth(note), y, note, Computer::IsRead(index) ? dim : bright);
        }
        y += tall;
    }
    if (opens)
    {
        ChooseRow();
    }
}

void OnUpdate(float seconds)
{
    if (hacking && (player.is_down || !target.computer.exists || !target.computer.locked))
    {
        Leave();
    }
    if (Computer::is_open && !was_open)
    {
        row     = 0;
        top_row = 0;
    }
    was_open = Computer::is_open;
    armed    = hacking;
    if (Input::is_paused)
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
        row = Math::Minimum(row, Math::Maximum(int64(RowCount()) - 1, 0));
        DrawFiles();
    }
}
