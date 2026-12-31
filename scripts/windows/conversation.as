#include "../shared/salvage.as"

const uint  list_rows   = 10;
const float quiet_after = 0.25;

const Content::TalkRules rules = "base:talk";

uint   highlighted = 0;
uint   chosen      = 0;
uint   lines_back  = 0;
uint   heard       = 0;
float  typed       = 0;
float  since       = 0;
uint   top_thing   = 0;
int    clicked     = -1;
int    opened      = -1;
int    turns       = 0;
bool   was_active  = false;
bool   lists       = false;
bool   looks_back  = false;
string last_line   = "";
string last_check  = "";
string remembered  = "\n";

float u       = 0;
float left    = 0;
float right   = 0;
float top     = 0;
float bottom  = 0;
float side    = 0;
float gap     = 0;
float border  = 0;
float panel_x = 0;
float box_x   = 0;
float box_y   = 0;
float box_w   = 0;

void LayOut()
{
    u       = Unit();
    gap     = u * 3;
    border  = u * 5;
    side    = Math::Maximum(u * 34, Ui::width * 0.055);
    left    = Ui::width * 0.02;
    right   = Ui::width * 0.98 - side - gap;
    top     = Ui::height * 0.105 + gap;
    bottom  = Ui::height * 0.905 - gap;
    panel_x = left + (right - left) * 0.5 + gap;
}

bool IsSaid()
{
    return rules.letters <= 0 || typed >= float(Dialogue::line.length);
}

string Recalled(string question)
{
    int found = remembered.Find("\n" + question + "\t");
    return found < 0 ? "" : remembered.Part(found + question.length + 2, remembered.Find("\n", found + 1) - found - int(question.length) - 2);
}

void Remember(string question, string answer)
{
    int found = remembered.Find("\n" + question + "\t");
    remembered = "\n" + question + "\t" + answer + (found < 0 ? remembered : remembered.Part(0, found) + remembered.Part(remembered.Find("\n", found + 1)));
}

uint InBox(uint index)
{
    string question = Dialogue::Option(index);
    string group    = Recalled(question);
    string name     = Recalled(question + " " + group);
    int    first    = -1;
    for (uint thing = 0; thing < Dialogue::AskCount(index); thing++)
    {
        if (Dialogue::AskGroup(index, thing) == group)
        {
            if (Dialogue::AskName(index, thing) == name)
            {
                return thing;
            }
            first = first < 0 ? int(thing) : first;
        }
    }
    return first < 0 ? 0 : uint(first);
}

void PutInBox(uint thing)
{
    string group = Dialogue::AskGroup(highlighted, thing);
    Remember(Dialogue::Option(highlighted), group);
    Remember(Dialogue::Option(highlighted) + " " + group, Dialogue::AskName(highlighted, thing));
    lists = false;
    Sound::Play("sound:tick");
}

void OpenList(uint index)
{
    highlighted = index;
    chosen      = InBox(index);
    lists       = true;
    Input::RestPointer();
    Sound::Play("sound:tick");
}

uint OptionCalled(string words)
{
    for (uint index = 0; index < Dialogue::option_count; index++)
    {
        if (Dialogue::Option(index) == words)
        {
            return index;
        }
    }
    return 0;
}

void FinishPick(bool picked, string said, string check)
{
    if (!picked)
    {
        return;
    }
    Sound::Play("sound:confirm");
    highlighted = OptionCalled(said);
    lists       = false;
    last_check  = check;
    if (Dialogue::marked.exists)
    {
        Ui::Notify("On your map: " + Dialogue::marked.name);
    }
}

void Choose(uint index)
{
    if (Dialogue::IsLocked(index))
    {
        highlighted = index;
        Sound::Play("sound:tick");
    }
    else
    {
        string said  = Dialogue::Option(index);
        string check = Dialogue::Check(index);
        FinishPick(Dialogue::AskCount(index) != 0 ? Dialogue::Pick(index, InBox(index)) : Dialogue::Pick(index), said, check);
    }
}

void TurnTone()
{
    Dialogue::tone = Dialogue::tone == Dialogue::Manner::polite ? Dialogue::Manner::plain : Dialogue::tone == Dialogue::Manner::plain ? Dialogue::Manner::blunt : Dialogue::Manner::polite;
    Sound::Play("sound:tick");
}

uint Moved(uint from, uint count, bool down)
{
    return count == 0 ? 0 : (from + (down ? 1 : count - 1)) % count;
}

uint GroupStart(uint thing)
{
    while (thing > 0 && Dialogue::AskGroup(highlighted, thing - 1) == Dialogue::AskGroup(highlighted, thing))
    {
        thing--;
    }
    return thing;
}

uint GroupEnd(uint thing)
{
    uint count = Dialogue::AskCount(highlighted);
    while (thing + 1 < count && Dialogue::AskGroup(highlighted, thing + 1) == Dialogue::AskGroup(highlighted, thing))
    {
        thing++;
    }
    return thing + 1;
}

void TurnSubject(bool onward)
{
    uint count = Dialogue::AskCount(highlighted);
    if (count == 0)
    {
        return;
    }
    uint now = lists ? chosen : InBox(highlighted);
    Remember(Dialogue::Option(highlighted), Dialogue::AskGroup(highlighted, onward ? GroupEnd(now) % count : (GroupStart(now) + count - 1) % count));
    chosen = InBox(highlighted);
    Sound::Play("sound:tick");
}

void MoveMark(bool down)
{
    if (looks_back)
    {
        lines_back = down ? (lines_back == 0 ? 0 : lines_back - 1) : lines_back + 1;
        return;
    }
    Sound::Play("sound:tick");
    if (lists)
    {
        chosen = GroupStart(chosen) + Moved(chosen - GroupStart(chosen), GroupEnd(chosen) - GroupStart(chosen), down);
        return;
    }
    highlighted = Moved(highlighted, Dialogue::option_count, down);
}

void Select()
{
    if (lists)
    {
        PutInBox(chosen);
    }
    else if (!IsSaid())
    {
        typed = Dialogue::line.length;
    }
    else
    {
        Choose(highlighted);
    }
}

void GoBack()
{
    if (looks_back || lists)
    {
        looks_back = false;
        lists      = false;
        return;
    }
    Dialogue::End();
}

void OnActionPressed(Content::Action action)
{
    if (!Dialogue::is_active || Message::is_open)
    {
        return;
    }
    if (action == "base:menu_back")
    {
        GoBack();
    }
    else if (action == "base:menu_up" || action == "base:menu_down")
    {
        MoveMark(action == "base:menu_down");
    }
    else if (action == "base:talk_history")
    {
        looks_back = !looks_back;
        lines_back = 0;
    }
    else if (looks_back)
    {
        return;
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        TurnSubject(action == "base:menu_right");
    }
    else if (action == "base:menu_select")
    {
        Select();
    }
    else if (action == "base:talk_tone")
    {
        TurnTone();
    }
    for (uint number = 1; number <= 9 && !lists; number++)
    {
        if (action == "base:quickslot" + number && number <= Dialogue::option_count)
        {
            if (Dialogue::AskCount(number - 1) != 0 && !Dialogue::IsLocked(number - 1))
            {
                OpenList(number - 1);
            }
            else
            {
                Choose(number - 1);
            }
        }
    }
}

float Mood()
{
    return (Dialogue::liking + 100) / 200.0;
}

string MoodName()
{
    return Mood() < 0.2 ? "COLD" : Mood() < 0.4 ? "WARY" : Mood() < 0.6 ? "STABLE" : Mood() < 0.8 ? "FRIENDLY" : "WARM";
}

uint MoodColour()
{
    return Mood() < 0.4 ? pink : Mood() < 0.6 ? purple : cactus;
}

Content::Location PlaceHere()
{
    Content::Location place = World::LocationAt(player.position);
    while (place.exists && place.name == "" && place.within.exists)
    {
        place = place.within;
    }
    return place;
}

void DrawHeading(float x, float y, float width, float height, string words, string below)
{
    Ui::font = "cyberfall:font_label";
    Glowing(x, y + height * 0.12, Fitted(words.upper, width), pink_text);
    Ui::font = "cyberfall:font_small";
    Ui::Text(x, y + height * 0.62, below.upper, pink_text_dim);
}

void DrawHeader()
{
    float             height = Ui::height * 0.075;
    float             y      = Ui::height * 0.03;
    float             inner  = height - border * 1.6;
    float             x      = left + border * 0.8 + u * 8;
    float             width  = right - left - border * 1.6;
    Content::Location place  = PlaceHere();
    Panel(left, y, right - left, height, border * 0.8);
    Lamp(left + border * 0.5, y + height * 0.5 - u * 3, u * 2, u * 6);
    Ui::Picture("saguaro", x, y + border * 0.8 + inner * 0.11, inner * 0.585, inner * 0.78);
    x += inner * 0.585 + u * 6;
    DrawHeading(x, y + border * 0.8, width * 0.36, inner, place.exists ? place.name : World::scene.name, place.exists && place.kind.exists ? place.kind.name : "District");
    if (Dialogue::speaker_job != "")
    {
        x = left + (right - left) * 0.5 + gap;
        Ui::Picture("sunset_seal", x, y + border * 0.8 + inner * 0.19, inner * 0.62, inner * 0.62);
        DrawHeading(x + inner * 0.62 + u * 6, y + border * 0.8, width * 0.4, inner, Dialogue::speaker_job, "Contact");
    }
}

void DrawName(float x, float y, float width, float height)
{
    float inner = u * 3;
    float line  = x + inner + u * 5;
    Panel(x, y, width, height, inner);
    Ui::font = "cyberfall:font_label";
    Ui::Text(line, y + inner + u * 2, "NAME", pink_text);
    float field_y = y + inner + (height - inner * 2) * 0.28;
    float field_h = (height - inner * 2) * 0.44;
    float field_w = width - inner * 2 - u * 10;
    Ui::Cut(line, field_y, field_w, field_h, u * 2, field_green);
    Ui::Outline(line - 1.5, field_y - 1.5, field_w + 3, field_h + 3, u * 2, 4, Ui::Faded(cactus, 0.18));
    Ui::Outline(line, field_y, field_w, field_h, u * 2, 1.5, Ui::Faded(cactus, 0.7));
    Ui::font = "cyberfall:font_name";
    Glowing(line + u * 4, field_y + (field_h - Ui::line_height) * 0.5, Fitted(Dialogue::speaker_name.upper, field_w - u * 8), cactus);
    Ui::font = "cyberfall:font_small";
    float  below = y + inner + (height - inner * 2) * 0.875 - Ui::line_height * 0.5;
    string about = Dialogue::speaker_job == "" ? "// " : "// " + Dialogue::speaker_job.upper + " // ";
    Ui::Text(line, below, about, cactus_dim);
    Ui::Text(line + Ui::TextWidth(about), below, MoodName(), MoodColour());
}

string WordsOf(uint index)
{
    return Dialogue::IsLocked(index) ? "[LOCKED] " + Dialogue::Option(index) + "   (" + Dialogue::Reason(index) + ")" : Dialogue::Option(index);
}

string CheckOf(uint index)
{
    return Dialogue::IsLocked(index) || Dialogue::Check(index) == "" ? "" : "[" + Dialogue::Check(index) + "] ";
}

float TextLeft()
{
    return u * 14;
}

float OptionHeight(uint index, float width)
{
    Ui::font = "cyberfall:font_reply";
    return Ui::WrappedHeight(Dialogue::AskCount(index) != 0 ? 100000 : width - TextLeft() - u * 3, "[0] " + CheckOf(index) + WordsOf(index)) + Ui::line_height * 0.6;
}

void DrawBox(uint index, float x, float y, float width, float height, bool live)
{
    uint   thing = InBox(index);
    string group = Dialogue::AskGroup(index, thing).upper;
    bool   open  = live && lists;
    bool   aimed = !lists && !Message::is_open && Input::IsOver(x, y, width, height);
    Ui::font = "cyberfall:font_small";
    float tab    = Ui::TextWidth(group) + u * 14;
    float middle = y + height * 0.5;
    uint  arrow  = live ? pink : pink_text_dim;
    if (Input::IsClicked(x + u * 1.5, y, tab, height))
    {
        turns = Input::pointer_x < x + u * 1.5 + tab * 0.5 ? -1 : 1;
    }
    else if (Input::IsClicked(x, y, width, height))
    {
        opened = int(index);
    }
    Ui::Cut(x, y, width, height, u * 2, aimed ? 0x0d3314e6 : open ? 0x081a0af2 : 0x050f08e6);
    if (live)
    {
        Ui::Outline(x - 1.5, y - 1.5, width + 3, height + 3, u * 2, 4, Ui::Faded(cactus, 0.18));
    }
    Ui::Outline(x, y, width, height, u * 2, aimed ? 2 : 1.2, live ? cactus : Ui::Faded(pink_text, 0.55));
    Ui::Rectangle(x + u * 1.5, y + u * 1.5, tab, height - u * 3, live ? 0x33144dd9 : 0x33144d8c);
    Ui::Line(x + u * 5.5, middle - height * 0.14, x + u * 3.5, middle, 1.5, arrow);
    Ui::Line(x + u * 3.5, middle, x + u * 5.5, middle + height * 0.14, 1.5, arrow);
    Ui::Line(x + tab - u * 2.5, middle - height * 0.14, x + tab - u * 0.5, middle, 1.5, arrow);
    Ui::Line(x + tab - u * 0.5, middle, x + tab - u * 2.5, middle + height * 0.14, 1.5, arrow);
    Ui::Text(x + u * 1.5 + (tab - Ui::TextWidth(group)) * 0.5, middle - Ui::line_height * 0.5, group, live ? purple : purple_dim);
    Ui::font = "cyberfall:font_reply";
    Ui::Text(x + tab + u * 5.5, middle - Ui::line_height * 0.5, Fitted(Dialogue::AskName(index, thing), width - tab - u * 16), live ? cactus : pink_pale);
    Ui::Line(x + width - u * 8.2, middle - u * 1.2, x + width - u * 6, middle + u * 1.2, 1.6, live ? cactus : pink_text);
    Ui::Line(x + width - u * 6, middle + u * 1.2, x + width - u * 3.8, middle - u * 1.2, 1.6, live ? cactus : pink_text);
    if (live)
    {
        box_x = x;
        box_y = y;
        box_w = width;
    }
}

void DrawOption(uint index, float x, float y, float width, float height)
{
    if (!lists && !Message::is_open && Input::IsOver(x, y, width, height))
    {
        highlighted = index;
    }
    if (Input::IsClicked(x, y, width, height))
    {
        clicked = int(index);
    }
    bool   shut   = Dialogue::IsLocked(index);
    bool   live   = index == highlighted && !shut;
    bool   asks   = Dialogue::AskCount(index) != 0;
    string number = "[" + (index + 1) + "] ";
    string check  = CheckOf(index);
    uint   colour = shut ? shut_grey : live ? cactus : Dialogue::WasAsked(index) ? pink_text_dim : pink_pale;
    Slot(x, y, width, height, live, shut);
    if (shut && index == highlighted)
    {
        Ui::Outline(x, y, width, height, u * 2.5, 1.6, shut_grey);
    }
    Ui::font = "cyberfall:font_reply";
    float  start  = x + TextLeft();
    float  words  = y + Ui::line_height * 0.3;
    string indent = "";
    for (uint letter = 0; letter < number.length + check.length; letter++)
    {
        indent += "-";
    }
    float room = asks ? 100000 : width - TextLeft() - u * 3;
    Ui::Text(start, words, number, shut ? shut_grey : live ? cactus : pink_text);
    Ui::Text(start + Ui::TextWidth(number), words, check, live ? purple : purple_dim);
    DrawBehind(start, words, room, indent.length, indent + WordsOf(index), colour, live);
    if (asks && !shut)
    {
        float after = start + Ui::TextWidth(indent + WordsOf(index)) + u * 3;
        Chevrons(after, y + height * 0.22, height * 1.1, height * 0.56, live);
        DrawBox(index, after + height * 1.3, y + height * 0.12, x + width - after - height * 1.3 - u * 4, height * 0.76, live);
    }
}

void DrawBehind(float x, float y, float width, uint skipped, string words, uint colour, bool glows)
{
    float  letter = Ui::TextWidth("0");
    uint   fits   = uint(Math::Maximum(Math::Floor(width / letter), 1));
    string first  = words.length <= fits ? words : words.Part(0, int(LastBreak(words, fits)));
    string rest   = words.Part(first.length);
    DrawLine(x + skipped * letter, y, first.Part(skipped), colour, glows);
    if (rest != "")
    {
        Ui::Wrapped(x, y + Ui::line_height, width, rest.StartsWith(" ") ? rest.Part(1) : rest, colour);
    }
}

uint LastBreak(string words, uint fits)
{
    for (uint place = fits; place > 0; place--)
    {
        if (words.Part(place, 1) == " ")
        {
            return place;
        }
    }
    return fits;
}

void DrawLine(float x, float y, string words, uint colour, bool glows)
{
    if (glows)
    {
        Glowing(x, y, words, colour);
    }
    else
    {
        Ui::Text(x, y, words, colour);
    }
}

void DrawSaid(float x, float y, float width, float height)
{
    float  inner  = u * 7.5;
    string base   = Dialogue::line + "_";
    uint   shown  = uint(Math::Minimum(rules.letters <= 0 ? float(Dialogue::line.length) : typed, float(Dialogue::line.length)));
    bool   blinks = clock * 2.2 - Math::Floor(clock * 2.2) < 0.55;
    Panel(x, y, width, height, u * 2.5);
    if (Dialogue::was_tested)
    {
        Ui::font = "cyberfall:font_tag";
        Glowing(x + inner, y + inner, "[" + (last_check == "" ? "" : last_check + " - ") + (Dialogue::passed ? "SUCCEEDED]" : "FAILED]"), Dialogue::passed ? green : pink);
        y += Ui::line_height + u * 2;
    }
    Ui::font = "cyberfall:font_speech";
    if (blinks && base.Part(shown, 1) != " ")
    {
        GlowingTyped(x + inner, y + inner, width - inner * 2, base.Part(0, int(shown)) + "_" + base.Part(shown + 1), shown + 1, cactus);
    }
    else
    {
        GlowingTyped(x + inner, y + inner, width - inner * 2, base, shown, cactus);
    }
}

void DrawPanel()
{
    float space   = u * 4;
    float width   = right - panel_x;
    float inside  = panel_x + border + space;
    float room    = width - border * 2 - space * 2;
    float name_h  = Math::Maximum(Ui::height * 0.14, (bottom - top - border * 2) * 0.22);
    float options = 0;
    Panel(panel_x, top, width, bottom - top, border);
    Lamp(panel_x + border * 0.3, top + (bottom - top) * 0.62, u * 1.6, u * 9);
    DrawName(inside, top + border + space, room - name_h - space, name_h);
    Panel(inside + room - name_h, top + border + space, name_h, name_h, u * 3);
    Ui::Picture("sunset_seal", inside + room - name_h + u * 6, top + border + space + u * 6, name_h - u * 12, name_h - u * 12);
    Lamp(inside + room - u * 9, top + border + space + u * 1.2, u * 6, u * 1.4);
    for (uint index = 0; index < Dialogue::option_count; index++)
    {
        options += OptionHeight(index, room) + u * 1.8;
    }
    float said_y = top + border + space * 2 + name_h;
    float row    = bottom - border - space - options;
    DrawSaid(inside, said_y, room, row - space - said_y);
    for (uint index = 0; index < Dialogue::option_count; index++)
    {
        float height = OptionHeight(index, room);
        DrawOption(index, inside, row, room, height);
        row += height + u * 1.8;
    }
}

void DrawWave(float x, float y, float width, float height)
{
    float strength = Math::Mix(0.85, 0.25, Mood());
    float before   = y + height * 0.5;
    Ui::Rectangle(x, y, width, height, 0x000d12cc);
    Ui::Outline(x, y, width, height, u * 1.5, 1, Ui::Faded(MoodColour(), 0.6));
    for (float step = 2; step < width - 2; step += 1.5)
    {
        float swing = 0.5 + 0.5 * Math::Sin(step * 4.6 + clock * 172) * Math::Sin(step * 2.9 - clock * 97);
        float now   = y + height * 0.5 + Math::Sin(step * 31.5 + clock * 516) * swing * Math::Sin(step / width * 180) * height * 0.45 * strength;
        Ui::Line(x + step - 1.5, before, x + step, now, 1.2, MoodColour());
        before = now;
    }
}

void DrawSignal()
{
    float x      = right + gap;
    float height = (bottom - top) * 0.78;
    float inner  = u * 2.5;
    float middle = x + side * 0.5;
    float wave_y = top + inner + (height - inner * 2) * 0.14;
    float wave_h = (height - inner * 2) * 0.6;
    uint  full   = uint(Math::Round(Mood() * 8));
    Panel(x, top, side, height, inner);
    Ui::font = "cyberfall:font_tag";
    Ui::Text(middle - Ui::TextWidth("SIGNAL") * 0.5, top + inner + u * 5, "SIGNAL", pink_text);
    DrawWave(x + inner + u * 3, wave_y, side - inner * 2 - u * 6, wave_h);
    GlowingCentered(middle, wave_y + wave_h + u * 4, MoodName(), MoodColour());
    float meter = wave_y + wave_h + u * 8 + Ui::line_height;
    float step  = (top + height - inner - u * 5 - meter) / 8;
    for (uint index = 0; index < 8; index++)
    {
        Ui::Rectangle(x + side * 0.3, meter + (7 - index) * step + 1, side * 0.4, step - 2, index < full ? MoodColour() : Ui::Faded(blue_dim, 0.25));
    }
    Lamp(x + side * 0.15, top + height + gap, u * 5, u * 1.4);
    Lamp(x + side * 0.55, top + height + gap, u * 5, u * 1.4);
    for (uint index = 0; index < 3; index++)
    {
        Pipe(x + side * (0.2 + index * 0.25), top + height + gap * 3, u * 3, bottom - top - height - gap * 3);
    }
}

void DrawTone(float x, float y, float width, float height, string words, uint colour, Dialogue::Manner tone)
{
    bool on = Dialogue::tone == tone;
    if (on)
    {
        Ui::Picture("soft_dot", x - u * 2, y - u * 2, width + u * 4, height + u * 4, Ui::Faded(colour, 0.3));
        Ui::Cut(x, y, width, height, u * 2, colour);
    }
    else
    {
        Ui::Outline(x, y, width, height, u * 2, 1, Ui::Faded(orange, 0.5));
    }
    Ui::Text(x + (width - Ui::TextWidth(words)) * 0.5, y + (height - Ui::line_height) * 0.5, words, on ? ink : Input::IsOver(x, y, width, height) ? pink_pale : pink_text_dim);
    if (!on && !Message::is_open && Input::IsClicked(x, y, width, height))
    {
        Dialogue::tone = tone;
        Sound::Play("sound:tick");
    }
}

string Keys()
{
    bool asks = Dialogue::AskCount(highlighted) != 0 && !Dialogue::IsLocked(highlighted);
    return Ui::Key("base:menu_up") + Ui::Key("base:menu_down") + " " + Ui::Key("base:menu_select") + (!asks ? " 1-9   " : lists ? " TAKE   " : " ASK   " + Ui::Key("base:quickslot" + (highlighted + 1)) + " LIST   ")
         + (asks ? Ui::Key("base:menu_left") + Ui::Key("base:menu_right") + " SUBJECT   " : "")
         + Ui::Key("base:talk_tone") + " TONE   " + Ui::Key("base:talk_history") + " LOG   " + Ui::Key("base:menu_back") + (lists || looks_back ? " BACK" : " LEAVE");
}

void DrawFooter()
{
    float y      = bottom + gap;
    float height = Ui::height * 0.065;
    float width  = Ui::width * 0.96;
    float inner  = border * 0.8;
    float button = Math::Maximum(u * 34, width * 0.08);
    float tall   = (height - inner * 2) * 0.62;
    float x      = left + inner + u * 22;
    Panel(left, y, width, height, inner);
    Lamp(left + width - border * 0.55, y + height * 0.3, u * 1.4, u * 5);
    Vents(left + inner + u * 4, y + inner + (height - inner * 2) * 0.25, u * 12, (height - inner * 2) * 0.5, 4);
    Ui::font = "cyberfall:font_small";
    Ui::Text(x, y + (height - Ui::line_height) * 0.5, "TONE", pink_text);
    x += u * 20;
    DrawTone(x,                       y + (height - tall) * 0.5, button, tall, "POLITE", purple, Dialogue::Manner::polite);
    DrawTone(x + button + u * 3,      y + (height - tall) * 0.5, button, tall, "NORMAL", green,  Dialogue::Manner::plain);
    DrawTone(x + button * 2 + u * 6,  y + (height - tall) * 0.5, button, tall, "BLUNT",  pink,   Dialogue::Manner::blunt);
    Ui::Help(left + width - inner - u * 8 - Ui::TextWidth(Keys().upper), y + (height - Ui::line_height) * 0.5, Keys().upper, pink_text_dim, cactus);
}

void DrawList()
{
    uint from  = GroupStart(chosen);
    uint count = GroupEnd(chosen) - from;
    uint shown = Math::Minimum(count, list_rows);
    uint first = from + FirstRow(top_thing > from ? top_thing - from : 0, chosen - from, count, list_rows);
    int  picks = -1;
    top_thing = first;
    Ui::font = "cyberfall:font_small";
    float head = Ui::line_height * 1.8;
    Ui::font = "cyberfall:font_reply";
    float item   = Ui::line_height * 1.35;
    float inner  = u * 3;
    float height = head + shown * item + inner * 3;
    float y      = box_y - height - u * 1.5;
    Panel(box_x - inner, y, box_w + inner * 2, height, inner);
    if (Input::IsClicked(box_x - inner, y, box_w + inner * 2, height))
    {
        clicked = -1;
        opened  = -1;
        turns   = 0;
        if (Input::pointer_y < y + inner + head)
        {
            turns = Input::pointer_x < box_x + box_w * 0.25 ? -1 : 1;
        }
    }
    else if (Input::WasPressed("base:menu_click") && clicked < 0 && turns == 0 && Input::pointer_y < bottom && TakesClicks())
    {
        lists = false;
    }
    Ui::font = "cyberfall:font_small";
    Ui::Text(box_x + u * 3, y + inner + head * 0.25, "< " + Dialogue::AskGroup(highlighted, chosen).upper + " >   " + (chosen - from + 1) + " OF " + count, purple);
    Ui::font = "cyberfall:font_reply";
    for (uint thing = first; thing < first + shown; thing++)
    {
        float row = y + inner + head + (thing - first) * item;
        if (Input::IsOver(box_x + u, row, box_w - u * 2, item))
        {
            chosen = thing;
        }
        if (Input::IsClicked(box_x + u, row, box_w - u * 2, item))
        {
            chosen = thing;
            picks  = int(thing);
        }
        if (thing == chosen)
        {
            Ui::Rectangle(box_x + u, row, box_w - u * 2, item, 0x0d3314e6);
            Ui::Rectangle(box_x + u, row + 2, 3, item - 4, cactus);
        }
        Ui::Text(box_x + u * 5, row + (item - Ui::line_height) * 0.5, Fitted(Dialogue::AskName(highlighted, thing), box_w - u * 10), thing == chosen ? cactus : pink_pale);
    }
    if (picks >= 0 && !Message::is_open)
    {
        PutInBox(uint(picks));
    }
}

bool TakesClicks()
{
    return since >= quiet_after && !Message::is_open;
}

void AnswerClick()
{
    if (Message::is_open || !Input::WasPressed("base:menu_click"))
    {
        return;
    }
    if (!IsSaid())
    {
        typed = Dialogue::line.length;
    }
    else if (TakesClicks() && turns != 0)
    {
        lists       = lists && (clicked < 0 || uint(clicked) == highlighted);
        highlighted = clicked < 0 ? highlighted : uint(clicked);
        TurnSubject(turns > 0);
    }
    else if (TakesClicks() && opened >= 0 && lists && uint(opened) == highlighted)
    {
        lists = false;
    }
    else if (TakesClicks() && opened >= 0)
    {
        OpenList(uint(opened));
    }
    else if (TakesClicks() && clicked >= 0)
    {
        lists = false;
        Choose(uint(clicked));
    }
}

void DrawHistory()
{
    float width  = Math::Minimum(Ui::width * 0.62, Ui::height * 1.25);
    float height = Ui::height * 0.8;
    float x      = (Ui::width - width) * 0.5;
    float y      = (Ui::height - height) * 0.5;
    float inner  = border + u * 6;
    uint  count  = Dialogue::history_count;
    lines_back = Math::Minimum(lines_back, count == 0 ? 0 : count - 1);
    Panel(x, y, width, height, border);
    Lamp(x + u * 1.5, y + height * 0.3, u * 1.6, u * 9);
    Lamp(x + width - u * 3, y + height * 0.5, u * 1.6, u * 9);
    Lamp(x + width * 0.8, y + height - u * 3.2, u * 9, u * 1.6);
    Ui::font = "cyberfall:font_label";
    Glowing(x + inner, y + border + u * 3, "LOG // " + Dialogue::speaker_name.upper, pink_text);
    float highest = y + border + u * 6 + Ui::line_height;
    Ui::font = "cyberfall:font_small";
    string back = (Ui::Key("base:menu_back") + " BACK").upper;
    float  row  = y + height - inner - Ui::line_height;
    Ui::Help(x + width - inner - Ui::TextWidth(back), row, back, pink_text_dim, cactus);
    row -= u * 3;
    Ui::font = "cyberfall:font_speech";
    for (uint past = lines_back; past < count; past++)
    {
        uint   index = count - 1 - past;
        string words = (Dialogue::IsPlayers(index) ? "> " : Dialogue::speaker_name.upper + ": ") + Dialogue::HistoryLine(index);
        row -= Ui::WrappedHeight(width - inner * 2, words) + Ui::height * 0.008;
        if (row < highest)
        {
            break;
        }
        Ui::Wrapped(x + inner, row, width - inner * 2, words, Dialogue::IsPlayers(index) ? pink_pale : cactus);
    }
}

void DrawFarewell()
{
    float width  = Math::Minimum(Ui::width * 0.5, Ui::height * 0.95);
    float x      = (Ui::width - width) * 0.5;
    Ui::font = "cyberfall:font_speech";
    float said   = Ui::WrappedHeight(width - u * 24, Dialogue::line);
    Ui::font = "cyberfall:font_label";
    float height = said + Ui::line_height + u * 24;
    float y      = Ui::height * 0.97 - height;
    Panel(x, y, width, height, border);
    Lamp(x + border * 0.3, y + height * 0.4, u * 1.6, u * 9);
    Glowing(x + u * 12, y + u * 9, Dialogue::speaker_name.upper, pink_text);
    float below = y + u * 12 + Ui::line_height;
    Ui::font = "cyberfall:font_speech";
    GlowingWrapped(x + u * 12, below, width - u * 24, Dialogue::line, cactus);
}

void FollowTalk(float seconds)
{
    bool goes_on = Dialogue::is_active && was_active;
    if (!goes_on || Dialogue::history_count != heard || Dialogue::line != last_line)
    {
        typed     = 0;
        since     = 0;
        heard     = Dialogue::history_count;
        last_line = Dialogue::line;
        if (Dialogue::is_active)
        {
            Input::RestPointer();
        }
    }
    clock      += seconds;
    typed      += seconds * rules.letters;
    since       = IsSaid() ? since + seconds : 0;
    highlighted = goes_on && highlighted < Dialogue::option_count ? highlighted : 0;
    lists       = goes_on && lists && Dialogue::AskCount(highlighted) != 0;
    chosen      = goes_on && chosen < Dialogue::AskCount(highlighted) ? chosen : 0;
    looks_back  = goes_on && looks_back;
    was_active  = Dialogue::is_active;
}

void OnUpdate(float seconds)
{
    if (Input::is_paused || player.is_down)
    {
        return;
    }
    FollowTalk(Message::is_open ? 0 : seconds);
    if (Dialogue::is_active && !Message::is_open && Input::wheel != 0)
    {
        MoveMark(Input::wheel < 0);
    }
    LayOut();
    lit     = 0;
    clicked = -1;
    opened  = -1;
    turns   = 0;
    if (Dialogue::is_active && looks_back)
    {
        DrawHistory();
    }
    else if (Dialogue::is_active)
    {
        DrawHeader();
        DrawPanel();
        DrawSignal();
        DrawFooter();
        if (lists)
        {
            DrawList();
        }
        AnswerClick();
    }
    else if (Dialogue::is_speaking && !Input::menu_open)
    {
        DrawFarewell();
    }
}
