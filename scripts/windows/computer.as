#include "../shared/oasis.as"

const uint  columns       = 2;
const uint  column_lines  = 12;
const uint  line_count    = 24;
const uint  line_width    = 12;
const uint  most_words    = 12;
const uint  fewest_words  = 5;
const uint  shown_answers = 7;

const float glass_share   = 0.76;
const float glass_top     = 0.10;
const float warm_seconds  = 0.35;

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
float  screen_time = 0;
float  lit_for     = 0;
float  read_for    = 0;

Content::ScreenLook look = "cyberfall:screen_public";
Content::File       last_read;

uint phosphor     = 0;
uint phosphor_dim = 0;
uint phosphor_low = 0;
uint title_ink    = 0;
uint glass_dark   = 0;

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

uint Shade(float red, float green, float blue, float share)
{
    return (uint(Math::Clamped(red * share, 0, 1) * 255) << 24) | (uint(Math::Clamped(green * share, 0, 1) * 255) << 16) | (uint(Math::Clamped(blue * share, 0, 1) * 255) << 8) | 255;
}

void UseLook(Object thing)
{
    look         = thing.computer.look.exists ? thing.computer.look : Content::ScreenLook("cyberfall:screen_public");
    phosphor     = Shade(look.red, look.green, look.blue, 1);
    phosphor_dim = Shade(look.red, look.green, look.blue, 0.64);
    phosphor_low = Shade(look.red, look.green, look.blue, 0.38);
    title_ink    = Shade(look.title_red, look.title_green, look.title_blue, 1);
    glass_dark   = Shade(look.back_red, look.back_green, look.back_blue, 1);
}

string Cased(string words)
{
    return look.capitals ? words.upper : words;
}

void Title(float x, float y, string words, uint colour)
{
    if (look.fringe > 0)
    {
        float aside = look.fringe * Ui::height / 1080 * (1 + 0.4 * Math::Sin(screen_time * 70));
        Ui::Text(x - aside, y, words, 0xff304030);
        Ui::Text(x + aside, y, words, 0x30a0ff30);
    }
    Ui::Text(x, y, words, colour);
}

uint LettersShown(float seconds)
{
    return look.types > 0 ? uint(seconds * look.types) : 1000000;
}

string Marked(uint index)
{
    return look.marks == "numbers" ? "[" + (index + 1) + "] " : look.marks == "boxes" ? "" : "> ";
}

string MonitorOf(Object thing)
{
    return thing.prototype.mesh == "cream_terminal" || thing.prototype.mesh == "teal_terminal" ? thing.prototype.mesh : "desk_monitor";
}

float GlassTall()
{
    return Ui::height * glass_share;
}

float GlassWide(bool is_desk)
{
    return GlassTall() * (is_desk ? 0.6848 * 1.1217 / 0.544 : 0.66 * 1.1111 / 0.5111);
}

float InnerLeft(Object thing)
{
    return (Ui::width - GlassWide(MonitorOf(thing) == "desk_monitor")) * 0.5 + Unit() * 14;
}

float InnerWide(Object thing)
{
    return GlassWide(MonitorOf(thing) == "desk_monitor") - Unit() * 28;
}

float InnerTop()
{
    return Ui::height * glass_top + Unit() * 13;
}

float InnerFoot()
{
    return Ui::height * glass_top + GlassTall() - Unit() * 13;
}

void DrawHead(float x, float y, float wide, string title, string side)
{
    bool is_bar = look.head == "bar";
    if (is_bar)
    {
        Ui::Rectangle(x, y - Unit() * 1.5, wide, Ui::line_height + Unit() * 3, title_ink);
    }
    Title(x + (is_bar ? Unit() * 4 : 0), y, title.upper, is_bar ? glass_dark : title_ink);
    TextRight(x + wide - (is_bar ? Unit() * 4 : 0), y, side, is_bar ? glass_dark : title_ink);
    if (look.head == "dashes")
    {
        string line = "";
        while (Ui::TextWidth(line + "-") <= wide)
        {
            line += "-";
        }
        Ui::Text(x, y + Ui::line_height * 0.8, line, phosphor_dim);
    }
    else if (!is_bar)
    {
        Ui::Rectangle(x, y + Ui::line_height * 1.3, wide,        Hair(),     Ui::Faded(title_ink, 0.5));
        Ui::Rectangle(x, y + Ui::line_height * 1.3, wide * 0.12, Hair() * 3, title_ink);
    }
}

float DrawMonitor(Object thing, string title, string side, string keys)
{
    UseLook(thing);
    float  u       = Unit();
    string monitor = MonitorOf(thing);
    bool   is_desk = monitor == "desk_monitor";
    float  tall    = GlassTall() / (is_desk ? 0.544 : 0.5111);
    float  wide    = tall * (is_desk ? 1.1217 : 1.1111);
    float  x       = (Ui::width - GlassWide(is_desk)) * 0.5;
    float  y       = Ui::height * glass_top;
    Ui::Rectangle(0, 0, Ui::width, Ui::height, 0x000000b0);
    for (uint piece = 0; piece < 4; piece++)
    {
        Ui::Picture("monitor_" + monitor + "_" + piece, (Ui::width - wide) * 0.5 + wide * (piece % 2 == 1 ? 500 : -4) / 1008, y - tall * (is_desk ? 0.1768 : 0.1889) + wide * (piece / 2 == 1 ? (is_desk ? 446 : 450) : -4) / 1008, wide * 512 / 1008, wide * (is_desk ? 458 : 462) / 1008);
    }
    Ui::Cut(x, y, GlassWide(is_desk), GlassTall(), u * 7, glass_dark);
    Ui::font = look.text_font;
    Ui::Rectangle(InnerLeft(thing), InnerFoot() - Ui::line_height * 1.4, InnerWide(thing), Hair(), phosphor_low);
    Ui::Help(InnerLeft(thing), InnerFoot() - Ui::line_height, keys, phosphor_dim, phosphor);
    Ui::font = look.title_font;
    DrawHead(InnerLeft(thing), InnerTop(), InnerWide(thing), title, side);
    return InnerTop() + Ui::line_height * 1.8;
}

void DrawGlass(Object thing)
{
    float u    = Unit();
    float x    = InnerLeft(thing) - u * 14;
    float wide = InnerWide(thing) + u * 28;
    float top  = Ui::height * glass_top;
    float open = Math::Clamped(lit_for / warm_seconds, 0, 1);
    float shut = GlassTall() * 0.5 * (1 - open * open);
    if (look.roll > 0)
    {
        for (uint band = 0; band < 4; band++)
        {
            float beam = GlassTall() * float((screen_time / look.roll + band * 0.012) % 1);
            Ui::Rectangle(x, top + beam, wide, Math::Minimum(u * 22, GlassTall() - beam), Ui::Faded(phosphor, 0.004));
        }
    }
    Ui::Tiled("scan_lines", x, top, wide, GlassTall(), scan_size, 0, Ui::Faded(0xffffffff, look.lines));
    Ui::Rectangle(x, top, wide, GlassTall(), Ui::Faded(glass_dark, look.flicker * (1 + Math::Sin(screen_time * 610) * Math::Sin(screen_time * 233))));
    if (open < 1)
    {
        Ui::Rectangle(x, top,                             wide, shut,        glass_dark);
        Ui::Rectangle(x, top + GlassTall() - shut,        wide, shut,        glass_dark);
        Ui::Rectangle(x, top + shut - Hair() * 2,         wide, Hair() * 4,  Ui::Faded(phosphor, 1 - open * 0.6));
        Ui::Rectangle(x, top + GlassTall() - shut - Hair() * 2, wide, Hair() * 4, Ui::Faded(phosphor, 1 - open * 0.6));
    }
}

void DrawMemory(float left, float top, float line_height)
{
    float cell        = Ui::TextWidth("0") * 1.1;
    bool  tries_one   = false;
    for (uint line = 0; line < line_count; line++)
    {
        string text   = LineAt(line);
        float  x      = left + (line / column_lines) * (line_width * cell + Ui::TextWidth("0000000"));
        float  y      = top + (line % column_lines) * line_height;
        Ui::Text(x, y, "" + (4096 + line * 16), phosphor_low);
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
            Ui::Rectangle(x + marked * cell - 1, y - (line_height - Ui::line_height) * 0.5, choice.length * cell + 2, line_height, phosphor);
        }
        for (uint column = 0; column < line_width; column++)
        {
            string letter = text.Part(column, 1);
            bool   lit    = marked >= 0 && int(column) >= marked && int(column) < marked + int(choice.length);
            Ui::Text(x + (column + 0.5) * cell - Ui::TextWidth(letter) * 0.5, y, letter, lit ? glass_dark : IsLetter(text[column]) ? phosphor : phosphor_dim);
        }
    }
    if (tries_one)
    {
        TryChoice();
    }
}

string TriesShown()
{
    string shown = "TRIES ";
    for (uint light = 0; light < MostTries(); light++)
    {
        shown += light < tries ? "#" : "-";
    }
    return shown;
}

void DrawHacking()
{
    float u    = Unit();
    float x    = InnerLeft(target);
    float row  = DrawMonitor(target, target.name + "  LOCKED", TriesShown(), KeysOf("base:menu_up", "base:menu_down") + KeysOf("base:menu_left", "base:menu_right") + " CHOOSE   " + KeysOf("base:menu_select") + " TRY IT   " + KeysOf("base:menu_back") + " LEAVE");
    Ui::font = look.text_font;
    float cell = Ui::TextWidth("0") * 1.1;
    float side = x + line_width * cell * 2 + Ui::TextWidth("0000000") * 2 + u * 14;
    float wide = x + InnerWide(target) - side;
    row += Ui::Wrapped(x, row, InnerWide(target), Cased("One of these words is the password. A wrong one tells how many letters are in the right place. Brackets may help."), phosphor_dim) + u * 5;
    float  step = (InnerFoot() - Ui::line_height * 1.4 - u * 5 - row) / column_lines;
    float  line = row;
    string rest = answers;
    for (uint shown = 0; shown < shown_answers && rest != ""; shown++)
    {
        int end = rest.Find("\n");
        line += Ui::Wrapped(side, line, wide, "> " + rest.Part(0, end), shown == 0 ? phosphor : phosphor_dim) + u * 3;
        rest = rest.Part(uint(end) + 1);
    }
    Ui::Text(side, row + step * (column_lines - 1), "> " + ChoiceIn(chosen) + (screen_time % 1 < 0.5 ? "_" : ""), phosphor);
    DrawMemory(x, row, step);
    DrawGlass(target);
}

void DrawFiles()
{
    Object        thing = Computer::thing;
    float         u     = Unit();
    float         x     = InnerLeft(thing);
    float         wide  = InnerWide(thing);
    Content::File open  = Computer::reading;
    float         y     = DrawMonitor(thing, thing.computer.files.exists && thing.computer.files.name != "" ? thing.computer.files.name : thing.name, open.exists ? "FILE" : "FILES", (open.exists || RowCount() == 0 ? "" : KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " OPEN   ") + KeysOf("base:menu_back") + (open.exists ? " BACK" : " LEAVE"));
    if (open.exists)
    {
        string words = Cased(open.text.Replaced("\\n", "\n"));
        Title(x, y, Cased(open.title), title_ink);
        y += Ui::line_height * 1.3;
        Ui::font = look.text_font;
        if (open.from != "")
        {
            Ui::Text(x, y, Cased("From " + open.from), phosphor_dim);
            y += Ui::line_height * 1.3;
        }
        y += u * 6;
        y += Ui::Typed(x, y, wide, words, LettersShown(read_for), phosphor);
        Ui::Text(x, y + u * 4, LettersShown(read_for) >= words.length && screen_time % 1 < 0.5 ? "_" : "", phosphor);
        DrawGlass(thing);
        return;
    }
    if (RowCount() == 0)
    {
        Ui::Text(x, y, Cased("Nothing is stored here."), phosphor_dim);
    }
    Ui::font = look.text_font;
    float tall = Ui::line_height * 1.5;
    uint  fits = uint((InnerFoot() - u * 14 - y) / (tall + (look.marks == "boxes" ? u * 2 : 0)));
    top_row = FirstRow(top_row, row, RowCount(), fits);
    for (uint index = top_row; index < RowCount() && index < top_row + fits; index++)
    {
        bool   is_file = index < Computer::count;
        Object works   = Computer::controls;
        string name    = is_file ? Computer::File(index).title : (!works.lock.exists ? "Switch " : works.lock.locked ? "Unlock " : "Lock ") + works.name;
        string from    = !is_file ? "" : Computer::File(index).from + (Computer::IsRead(index) ? "" : "  * NEW");
        uint   colour  = is_file && Computer::IsRead(index) ? phosphor_dim : phosphor;
        if (Input::IsOver(x, y, wide, tall))
        {
            row = index;
        }
        if (index == row)
        {
            Ui::Rectangle(x, y, wide, tall, phosphor);
            colour = glass_dark;
        }
        else if (look.marks == "boxes")
        {
            Ui::Outline(x, y + 1, wide, tall - 2, 0, Hair(), phosphor_low);
            Ui::Rectangle(x, y + 1, Hair() * 3, tall - 2, title_ink);
        }
        Ui::Text(x + u * 5, y + (tall - Ui::line_height) * 0.5, Fitted(Cased(Marked(index) + name), wide - Ui::TextWidth(Cased(from)) - u * 16), colour);
        TextRight(x + wide - u * 4, y + (tall - Ui::line_height) * 0.5, Cased(from), colour);
        if (Input::IsClicked(x, y, wide, tall))
        {
            row = index;
            Input::Press("base:menu_select");
        }
        y += tall + (look.marks == "boxes" ? u * 2 : 0);
    }
    DrawGlass(thing);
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
    screen_time += seconds;
    lit_for      = hacking || was_open ? lit_for + seconds : 0;
    read_for     = Computer::reading.exists && Computer::reading == last_read ? read_for + seconds : 0;
    last_read    = Computer::reading;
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
