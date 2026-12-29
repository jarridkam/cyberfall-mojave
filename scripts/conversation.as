#include "salvage.as"

const uint  list_rows   = 10;
const float quiet_after = 0.25;

const content::talk_rules rules = "base:talk";

uint   highlighted = 0;
uint   chosen      = 0;
uint   lines_back  = 0;
uint   heard       = 0;
float  typed       = 0;
float  since       = 0;
uint   top_thing   = 0;
int    clicked     = -1;
int    turns       = 0;
bool   was_active  = false;
bool   lists       = false;
bool   looks_back  = false;
string last_line   = "";
string last_check  = "";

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

void lay_out()
{
    u       = unit();
    gap     = u * 3;
    border  = u * 5;
    side    = math::maximum(u * 34, ui::width * 0.055);
    left    = ui::width * 0.02;
    right   = ui::width * 0.98 - side - gap;
    top     = ui::height * 0.105 + gap;
    bottom  = ui::height * 0.905 - gap;
    panel_x = left + (right - left) * 0.5 + gap;
}

bool is_said()
{
    return rules.letters <= 0 || typed >= float(dialogue::line.length);
}

void finish_pick(bool picked, string check)
{
    if (!picked)
    {
        return;
    }
    sound::play("sound:confirm");
    highlighted = 0;
    chosen      = 0;
    lists       = false;
    last_check  = check;
    if (dialogue::marked.exists)
    {
        ui::notify("On your map: " + dialogue::marked.name);
    }
}

void choose(uint index)
{
    if (dialogue::is_locked(index))
    {
        highlighted = index;
        sound::play("sound:tick");
    }
    else if (dialogue::ask_count(index) != 0)
    {
        chosen      = index == highlighted ? chosen : 0;
        highlighted = index;
        lists       = true;
        input::rest_pointer();
        sound::play("sound:tick");
    }
    else
    {
        string check = dialogue::check(index);
        finish_pick(dialogue::pick(index), check);
    }
}

void turn_tone()
{
    dialogue::tone = dialogue::tone == dialogue::manner::polite ? dialogue::manner::plain : dialogue::tone == dialogue::manner::plain ? dialogue::manner::blunt : dialogue::manner::polite;
    sound::play("sound:tick");
}

uint moved(uint from, uint count, bool down)
{
    return count == 0 ? 0 : (from + (down ? 1 : count - 1)) % count;
}

uint group_start(uint thing)
{
    while (thing > 0 && dialogue::ask_group(highlighted, thing - 1) == dialogue::ask_group(highlighted, thing))
    {
        thing--;
    }
    return thing;
}

uint group_end(uint thing)
{
    uint count = dialogue::ask_count(highlighted);
    while (thing + 1 < count && dialogue::ask_group(highlighted, thing + 1) == dialogue::ask_group(highlighted, thing))
    {
        thing++;
    }
    return thing + 1;
}

void turn_subject(bool onward)
{
    uint count = dialogue::ask_count(highlighted);
    if (count == 0)
    {
        return;
    }
    chosen = onward ? group_end(chosen) % count : group_start((group_start(chosen) + count - 1) % count);
    sound::play("sound:tick");
}

void move_mark(bool down)
{
    if (looks_back)
    {
        lines_back = down ? (lines_back == 0 ? 0 : lines_back - 1) : lines_back + 1;
        return;
    }
    sound::play("sound:tick");
    if (lists)
    {
        chosen = group_start(chosen) + moved(chosen - group_start(chosen), group_end(chosen) - group_start(chosen), down);
        return;
    }
    highlighted = moved(highlighted, dialogue::option_count, down);
    chosen      = 0;
}

void select()
{
    if (lists)
    {
        finish_pick(dialogue::pick(highlighted, chosen), "");
    }
    else if (!is_said())
    {
        typed = dialogue::line.length;
    }
    else
    {
        choose(highlighted);
    }
}

void go_back()
{
    if (looks_back || lists)
    {
        looks_back = false;
        lists      = false;
        return;
    }
    dialogue::end();
}

void on_action_pressed(content::action action)
{
    if (!dialogue::is_active || message::is_open)
    {
        return;
    }
    if (action == "base:menu_back")
    {
        go_back();
    }
    else if (action == "base:menu_up" || action == "base:menu_down")
    {
        move_mark(action == "base:menu_down");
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
        turn_subject(action == "base:menu_right");
    }
    else if (action == "base:menu_select")
    {
        select();
    }
    else if (action == "base:talk_tone")
    {
        turn_tone();
    }
    for (uint number = 1; number <= 9 && !lists; number++)
    {
        if (action == "base:quickslot" + number && number <= dialogue::option_count)
        {
            choose(number - 1);
        }
    }
}

float mood()
{
    return (dialogue::liking + 100) / 200.0;
}

string mood_name()
{
    return mood() < 0.2 ? "COLD" : mood() < 0.4 ? "WARY" : mood() < 0.6 ? "STABLE" : mood() < 0.8 ? "FRIENDLY" : "WARM";
}

uint mood_colour()
{
    return mood() < 0.4 ? pink : mood() < 0.6 ? purple : cactus;
}

content::location place_here()
{
    content::location place = world::location_at(player.position);
    while (place.exists && place.name == "" && place.within.exists)
    {
        place = place.within;
    }
    return place;
}

void draw_heading(float x, float y, float width, float height, string words, string below)
{
    ui::font = "cyberfall:font_label";
    glowing(x, y + height * 0.12, fitted(words.upper, width), pink_text);
    ui::font = "cyberfall:font_small";
    ui::text(x, y + height * 0.62, below.upper, pink_text_dim);
}

void draw_header()
{
    float             height = ui::height * 0.075;
    float             y      = ui::height * 0.03;
    float             inner  = height - border * 1.6;
    float             x      = left + border * 0.8 + u * 8;
    float             width  = right - left - border * 1.6;
    content::location place  = place_here();
    panel(left, y, right - left, height, border * 0.8);
    lamp(left + border * 0.5, y + height * 0.5 - u * 3, u * 2, u * 6);
    ui::picture("saguaro", x, y + border * 0.8 + inner * 0.11, inner * 0.585, inner * 0.78);
    x += inner * 0.585 + u * 6;
    draw_heading(x, y + border * 0.8, width * 0.36, inner, place.exists ? place.name : world::scene.name, place.exists && place.kind.exists ? place.kind.name : "District");
    if (dialogue::speaker_job != "")
    {
        x = left + (right - left) * 0.5 + gap;
        ui::picture("sunset_seal", x, y + border * 0.8 + inner * 0.19, inner * 0.62, inner * 0.62);
        draw_heading(x + inner * 0.62 + u * 6, y + border * 0.8, width * 0.4, inner, dialogue::speaker_job, "Contact");
    }
}

void draw_name(float x, float y, float width, float height)
{
    float inner = u * 3;
    float line  = x + inner + u * 5;
    panel(x, y, width, height, inner);
    ui::font = "cyberfall:font_label";
    ui::text(line, y + inner + u * 2, "NAME", pink_text);
    float field_y = y + inner + (height - inner * 2) * 0.28;
    float field_h = (height - inner * 2) * 0.44;
    float field_w = width - inner * 2 - u * 10;
    ui::cut(line, field_y, field_w, field_h, u * 2, field_green);
    ui::outline(line - 1.5, field_y - 1.5, field_w + 3, field_h + 3, u * 2, 4, ui::faded(cactus, 0.18));
    ui::outline(line, field_y, field_w, field_h, u * 2, 1.5, ui::faded(cactus, 0.7));
    ui::font = "cyberfall:font_name";
    glowing(line + u * 4, field_y + (field_h - ui::line_height) * 0.5, fitted(dialogue::speaker_name.upper, field_w - u * 8), cactus);
    ui::font = "cyberfall:font_small";
    float  below = y + inner + (height - inner * 2) * 0.875 - ui::line_height * 0.5;
    string about = dialogue::speaker_job == "" ? "// " : "// " + dialogue::speaker_job.upper + " // ";
    ui::text(line, below, about, cactus_dim);
    ui::text(line + ui::text_width(about), below, mood_name(), mood_colour());
}

string words_of(uint index)
{
    return dialogue::is_locked(index) ? "[LOCKED] " + dialogue::option(index) + "   (" + dialogue::reason(index) + ")" : dialogue::option(index);
}

string check_of(uint index)
{
    return dialogue::is_locked(index) || dialogue::check(index) == "" ? "" : "[" + dialogue::check(index) + "] ";
}

float text_left()
{
    return u * 14;
}

float option_height(uint index, float width)
{
    ui::font = "cyberfall:font_reply";
    return ui::wrapped_height(dialogue::ask_count(index) != 0 ? 100000 : width - text_left() - u * 3, "[0] " + check_of(index) + words_of(index)) + ui::line_height * 0.6;
}

void draw_box(uint index, float x, float y, float width, float height, bool live)
{
    uint   thing = live ? chosen : 0;
    string group = dialogue::ask_group(index, thing).upper;
    ui::font = "cyberfall:font_small";
    float tab    = ui::text_width(group) + u * 14;
    float middle = y + height * 0.5;
    uint  arrow  = live ? pink : pink_text_dim;
    if (input::is_clicked(x + u * 1.5, y, tab, height))
    {
        turns = input::pointer_x < x + u * 1.5 + tab * 0.5 ? -1 : 1;
    }
    ui::cut(x, y, width, height, u * 2, live && lists ? 0x081a0af2 : 0x050f08e6);
    if (live)
    {
        ui::outline(x - 1.5, y - 1.5, width + 3, height + 3, u * 2, 4, ui::faded(cactus, 0.18));
    }
    ui::outline(x, y, width, height, u * 2, 1.2, live ? cactus : ui::faded(pink_text, 0.55));
    ui::rectangle(x + u * 1.5, y + u * 1.5, tab, height - u * 3, live ? 0x33144dd9 : 0x33144d8c);
    ui::line(x + u * 5.5, middle - height * 0.14, x + u * 3.5, middle, 1.5, arrow);
    ui::line(x + u * 3.5, middle, x + u * 5.5, middle + height * 0.14, 1.5, arrow);
    ui::line(x + tab - u * 2.5, middle - height * 0.14, x + tab - u * 0.5, middle, 1.5, arrow);
    ui::line(x + tab - u * 0.5, middle, x + tab - u * 2.5, middle + height * 0.14, 1.5, arrow);
    ui::text(x + u * 1.5 + (tab - ui::text_width(group)) * 0.5, middle - ui::line_height * 0.5, group, live ? purple : purple_dim);
    ui::font = "cyberfall:font_reply";
    ui::text(x + tab + u * 5.5, middle - ui::line_height * 0.5, fitted(dialogue::ask_name(index, thing), width - tab - u * 16), live ? cactus : pink_pale);
    ui::line(x + width - u * 8.2, middle - u * 1.2, x + width - u * 6, middle + u * 1.2, 1.6, live ? cactus : pink_text);
    ui::line(x + width - u * 6, middle + u * 1.2, x + width - u * 3.8, middle - u * 1.2, 1.6, live ? cactus : pink_text);
    if (live)
    {
        box_x = x;
        box_y = y;
        box_w = width;
    }
}

void draw_option(uint index, float x, float y, float width, float height)
{
    if (!lists && !message::is_open && input::is_over(x, y, width, height))
    {
        highlighted = index;
    }
    if (input::is_clicked(x, y, width, height))
    {
        clicked = int(index);
    }
    bool   shut   = dialogue::is_locked(index);
    bool   live   = index == highlighted && !shut;
    bool   asks   = dialogue::ask_count(index) != 0;
    string number = "[" + (index + 1) + "] ";
    string check  = check_of(index);
    uint   colour = shut ? shut_grey : live ? cactus : dialogue::was_asked(index) ? pink_text_dim : pink_pale;
    slot(x, y, width, height, live, shut);
    if (shut && index == highlighted)
    {
        ui::outline(x, y, width, height, u * 2.5, 1.6, shut_grey);
    }
    ui::font = "cyberfall:font_reply";
    float  start  = x + text_left();
    float  words  = y + ui::line_height * 0.3;
    string indent = "";
    for (uint letter = 0; letter < number.length + check.length; letter++)
    {
        indent += "-";
    }
    float room = asks ? 100000 : width - text_left() - u * 3;
    ui::text(start, words, number, shut ? shut_grey : live ? cactus : pink_text);
    ui::text(start + ui::text_width(number), words, check, live ? purple : purple_dim);
    draw_behind(start, words, room, indent.length, indent + words_of(index), colour, live);
    if (asks && !shut)
    {
        float after = start + ui::text_width(indent + words_of(index)) + u * 3;
        chevrons(after, y + height * 0.22, height * 1.1, height * 0.56, live);
        draw_box(index, after + height * 1.3, y + height * 0.12, x + width - after - height * 1.3 - u * 4, height * 0.76, live);
    }
}

void draw_behind(float x, float y, float width, uint skipped, string words, uint colour, bool glows)
{
    float  letter = ui::text_width("0");
    uint   fits   = uint(math::maximum(math::floor(width / letter), 1));
    string first  = words.length <= fits ? words : words.part(0, int(last_break(words, fits)));
    string rest   = words.part(first.length);
    draw_line(x + skipped * letter, y, first.part(skipped), colour, glows);
    if (rest != "")
    {
        ui::wrapped(x, y + ui::line_height, width, rest.starts_with(" ") ? rest.part(1) : rest, colour);
    }
}

uint last_break(string words, uint fits)
{
    for (uint place = fits; place > 0; place--)
    {
        if (words.part(place, 1) == " ")
        {
            return place;
        }
    }
    return fits;
}

void draw_line(float x, float y, string words, uint colour, bool glows)
{
    if (glows)
    {
        glowing(x, y, words, colour);
    }
    else
    {
        ui::text(x, y, words, colour);
    }
}

void draw_said(float x, float y, float width, float height)
{
    float  inner  = u * 7.5;
    string base   = dialogue::line + "_";
    uint   shown  = uint(math::minimum(rules.letters <= 0 ? float(dialogue::line.length) : typed, float(dialogue::line.length)));
    bool   blinks = clock * 2.2 - math::floor(clock * 2.2) < 0.55;
    panel(x, y, width, height, u * 2.5);
    if (dialogue::was_tested)
    {
        ui::font = "cyberfall:font_tag";
        glowing(x + inner, y + inner, "[" + (last_check == "" ? "" : last_check + " - ") + (dialogue::passed ? "SUCCEEDED]" : "FAILED]"), dialogue::passed ? green : pink);
        y += ui::line_height + u * 2;
    }
    ui::font = "cyberfall:font_speech";
    if (blinks && base.part(shown, 1) != " ")
    {
        glowing_typed(x + inner, y + inner, width - inner * 2, base.part(0, int(shown)) + "_" + base.part(shown + 1), shown + 1, cactus);
    }
    else
    {
        glowing_typed(x + inner, y + inner, width - inner * 2, base, shown, cactus);
    }
}

void draw_panel()
{
    float space   = u * 4;
    float width   = right - panel_x;
    float inside  = panel_x + border + space;
    float room    = width - border * 2 - space * 2;
    float name_h  = math::maximum(ui::height * 0.14, (bottom - top - border * 2) * 0.22);
    float options = 0;
    panel(panel_x, top, width, bottom - top, border);
    lamp(panel_x + border * 0.3, top + (bottom - top) * 0.62, u * 1.6, u * 9);
    draw_name(inside, top + border + space, room - name_h - space, name_h);
    panel(inside + room - name_h, top + border + space, name_h, name_h, u * 3);
    ui::picture("sunset_seal", inside + room - name_h + u * 6, top + border + space + u * 6, name_h - u * 12, name_h - u * 12);
    lamp(inside + room - u * 9, top + border + space + u * 1.2, u * 6, u * 1.4);
    for (uint index = 0; index < dialogue::option_count; index++)
    {
        options += option_height(index, room) + u * 1.8;
    }
    float said_y = top + border + space * 2 + name_h;
    float row    = bottom - border - space - options;
    draw_said(inside, said_y, room, row - space - said_y);
    for (uint index = 0; index < dialogue::option_count; index++)
    {
        float height = option_height(index, room);
        draw_option(index, inside, row, room, height);
        row += height + u * 1.8;
    }
}

void draw_wave(float x, float y, float width, float height)
{
    float strength = math::mix(0.85, 0.25, mood());
    float before   = y + height * 0.5;
    ui::rectangle(x, y, width, height, 0x000d12cc);
    ui::outline(x, y, width, height, u * 1.5, 1, ui::faded(mood_colour(), 0.6));
    for (float step = 2; step < width - 2; step += 1.5)
    {
        float swing = 0.5 + 0.5 * math::sin(step * 4.6 + clock * 172) * math::sin(step * 2.9 - clock * 97);
        float now   = y + height * 0.5 + math::sin(step * 31.5 + clock * 516) * swing * math::sin(step / width * 180) * height * 0.45 * strength;
        ui::line(x + step - 1.5, before, x + step, now, 1.2, mood_colour());
        before = now;
    }
}

void draw_signal()
{
    float x      = right + gap;
    float height = (bottom - top) * 0.78;
    float inner  = u * 2.5;
    float middle = x + side * 0.5;
    float wave_y = top + inner + (height - inner * 2) * 0.14;
    float wave_h = (height - inner * 2) * 0.6;
    uint  full   = uint(math::round(mood() * 8));
    panel(x, top, side, height, inner);
    ui::font = "cyberfall:font_tag";
    ui::text(middle - ui::text_width("SIGNAL") * 0.5, top + inner + u * 5, "SIGNAL", pink_text);
    draw_wave(x + inner + u * 3, wave_y, side - inner * 2 - u * 6, wave_h);
    glowing_centered(middle, wave_y + wave_h + u * 4, mood_name(), mood_colour());
    float meter = wave_y + wave_h + u * 8 + ui::line_height;
    float step  = (top + height - inner - u * 5 - meter) / 8;
    for (uint index = 0; index < 8; index++)
    {
        ui::rectangle(x + side * 0.3, meter + (7 - index) * step + 1, side * 0.4, step - 2, index < full ? mood_colour() : ui::faded(blue_dim, 0.25));
    }
    lamp(x + side * 0.15, top + height + gap, u * 5, u * 1.4);
    lamp(x + side * 0.55, top + height + gap, u * 5, u * 1.4);
    for (uint index = 0; index < 3; index++)
    {
        pipe(x + side * (0.2 + index * 0.25), top + height + gap * 3, u * 3, bottom - top - height - gap * 3);
    }
}

void draw_tone(float x, float y, float width, float height, string words, uint colour, dialogue::manner tone)
{
    bool on = dialogue::tone == tone;
    if (on)
    {
        ui::picture("soft_dot", x - u * 2, y - u * 2, width + u * 4, height + u * 4, ui::faded(colour, 0.3));
        ui::cut(x, y, width, height, u * 2, colour);
    }
    else
    {
        ui::outline(x, y, width, height, u * 2, 1, ui::faded(orange, 0.5));
    }
    ui::text(x + (width - ui::text_width(words)) * 0.5, y + (height - ui::line_height) * 0.5, words, on ? ink : input::is_over(x, y, width, height) ? pink_pale : pink_text_dim);
    if (!on && !message::is_open && input::is_clicked(x, y, width, height))
    {
        dialogue::tone = tone;
        sound::play("sound:tick");
    }
}

string keys()
{
    return ui::key("base:menu_up") + ui::key("base:menu_down") + " " + ui::key("base:menu_select") + " 1-9   "
         + (dialogue::ask_count(highlighted) != 0 ? ui::key("base:menu_left") + ui::key("base:menu_right") + " SUBJECT   " : "")
         + ui::key("base:talk_tone") + " TONE   " + ui::key("base:talk_history") + " LOG   " + ui::key("base:menu_back") + (lists || looks_back ? " BACK" : " LEAVE");
}

void draw_footer()
{
    float y      = bottom + gap;
    float height = ui::height * 0.065;
    float width  = ui::width * 0.96;
    float inner  = border * 0.8;
    float button = math::maximum(u * 34, width * 0.08);
    float tall   = (height - inner * 2) * 0.62;
    float x      = left + inner + u * 22;
    panel(left, y, width, height, inner);
    lamp(left + width - border * 0.55, y + height * 0.3, u * 1.4, u * 5);
    vents(left + inner + u * 4, y + inner + (height - inner * 2) * 0.25, u * 12, (height - inner * 2) * 0.5, 4);
    ui::font = "cyberfall:font_small";
    ui::text(x, y + (height - ui::line_height) * 0.5, "TONE", pink_text);
    x += u * 20;
    draw_tone(x,                       y + (height - tall) * 0.5, button, tall, "POLITE", purple, dialogue::manner::polite);
    draw_tone(x + button + u * 3,      y + (height - tall) * 0.5, button, tall, "NORMAL", green,  dialogue::manner::plain);
    draw_tone(x + button * 2 + u * 6,  y + (height - tall) * 0.5, button, tall, "BLUNT",  pink,   dialogue::manner::blunt);
    ui::help(left + width - inner - u * 8 - ui::text_width(keys().upper), y + (height - ui::line_height) * 0.5, keys().upper, pink_text_dim, cactus);
}

void draw_list()
{
    uint from  = group_start(chosen);
    uint count = group_end(chosen) - from;
    uint shown = math::minimum(count, list_rows);
    uint first = from + first_row(top_thing > from ? top_thing - from : 0, chosen - from, count, list_rows);
    int  picks = -1;
    top_thing = first;
    ui::font = "cyberfall:font_small";
    float head = ui::line_height * 1.8;
    ui::font = "cyberfall:font_reply";
    float item   = ui::line_height * 1.35;
    float inner  = u * 3;
    float height = head + shown * item + inner * 3;
    float y      = box_y - height - u * 1.5;
    panel(box_x - inner, y, box_w + inner * 2, height, inner);
    if (input::is_clicked(box_x - inner, y, box_w + inner * 2, height))
    {
        clicked = -1;
        turns   = 0;
        if (input::pointer_y < y + inner + head)
        {
            turns = input::pointer_x < box_x + box_w * 0.25 ? -1 : 1;
        }
    }
    else if (input::was_pressed("base:menu_click") && clicked < 0 && turns == 0 && takes_clicks())
    {
        lists = false;
    }
    ui::font = "cyberfall:font_small";
    ui::text(box_x + u * 3, y + inner + head * 0.25, "< " + dialogue::ask_group(highlighted, chosen).upper + " >   " + (chosen - from + 1) + " OF " + count, purple);
    ui::font = "cyberfall:font_reply";
    for (uint thing = first; thing < first + shown; thing++)
    {
        float row = y + inner + head + (thing - first) * item;
        if (input::is_over(box_x + u, row, box_w - u * 2, item))
        {
            chosen = thing;
        }
        if (input::is_clicked(box_x + u, row, box_w - u * 2, item))
        {
            chosen = thing;
            picks  = int(thing);
        }
        if (thing == chosen)
        {
            ui::rectangle(box_x + u, row, box_w - u * 2, item, 0x0d3314e6);
            ui::rectangle(box_x + u, row + 2, 3, item - 4, cactus);
        }
        ui::text(box_x + u * 5, row + (item - ui::line_height) * 0.5, fitted(dialogue::ask_name(highlighted, thing), box_w - u * 10), thing == chosen ? cactus : pink_pale);
    }
    if (picks >= 0 && takes_clicks())
    {
        select();
    }
}

bool takes_clicks()
{
    return since >= quiet_after && !message::is_open;
}

void answer_click()
{
    if (message::is_open || !input::was_pressed("base:menu_click"))
    {
        return;
    }
    if (!is_said())
    {
        typed = dialogue::line.length;
    }
    else if (takes_clicks() && turns != 0)
    {
        chosen      = clicked < 0 || uint(clicked) == highlighted ? chosen : 0;
        highlighted = clicked < 0 ? highlighted : uint(clicked);
        turn_subject(turns > 0);
    }
    else if (takes_clicks() && clicked >= 0 && lists && uint(clicked) == highlighted)
    {
        lists = false;
    }
    else if (takes_clicks() && clicked >= 0)
    {
        lists = false;
        choose(uint(clicked));
    }
}

void draw_history()
{
    float width  = math::minimum(ui::width * 0.62, ui::height * 1.25);
    float height = ui::height * 0.8;
    float x      = (ui::width - width) * 0.5;
    float y      = (ui::height - height) * 0.5;
    float inner  = border + u * 6;
    uint  count  = dialogue::history_count;
    lines_back = math::minimum(lines_back, count == 0 ? 0 : count - 1);
    panel(x, y, width, height, border);
    lamp(x + u * 1.5, y + height * 0.3, u * 1.6, u * 9);
    lamp(x + width - u * 3, y + height * 0.5, u * 1.6, u * 9);
    lamp(x + width * 0.8, y + height - u * 3.2, u * 9, u * 1.6);
    ui::font = "cyberfall:font_label";
    glowing(x + inner, y + border + u * 3, "LOG // " + dialogue::speaker_name.upper, pink_text);
    float highest = y + border + u * 6 + ui::line_height;
    ui::font = "cyberfall:font_small";
    string back = (ui::key("base:menu_back") + " BACK").upper;
    float  row  = y + height - inner - ui::line_height;
    ui::help(x + width - inner - ui::text_width(back), row, back, pink_text_dim, cactus);
    row -= u * 3;
    ui::font = "cyberfall:font_speech";
    for (uint past = lines_back; past < count; past++)
    {
        uint   index = count - 1 - past;
        string words = (dialogue::is_players(index) ? "> " : dialogue::speaker_name.upper + ": ") + dialogue::history_line(index);
        row -= ui::wrapped_height(width - inner * 2, words) + ui::height * 0.008;
        if (row < highest)
        {
            break;
        }
        ui::wrapped(x + inner, row, width - inner * 2, words, dialogue::is_players(index) ? pink_pale : cactus);
    }
}

void draw_farewell()
{
    float width  = math::minimum(ui::width * 0.5, ui::height * 0.95);
    float x      = (ui::width - width) * 0.5;
    ui::font = "cyberfall:font_speech";
    float said   = ui::wrapped_height(width - u * 24, dialogue::line);
    ui::font = "cyberfall:font_label";
    float height = said + ui::line_height + u * 24;
    float y      = ui::height * 0.97 - height;
    panel(x, y, width, height, border);
    lamp(x + border * 0.3, y + height * 0.4, u * 1.6, u * 9);
    glowing(x + u * 12, y + u * 9, dialogue::speaker_name.upper, pink_text);
    float below = y + u * 12 + ui::line_height;
    ui::font = "cyberfall:font_speech";
    glowing_wrapped(x + u * 12, below, width - u * 24, dialogue::line, cactus);
}

void follow_talk(float seconds)
{
    bool goes_on = dialogue::is_active && was_active;
    if (!goes_on || dialogue::history_count != heard || dialogue::line != last_line)
    {
        typed     = 0;
        since     = 0;
        heard     = dialogue::history_count;
        last_line = dialogue::line;
        if (dialogue::is_active)
        {
            input::rest_pointer();
        }
    }
    clock      += seconds;
    typed      += seconds * rules.letters;
    since       = is_said() ? since + seconds : 0;
    highlighted = goes_on && highlighted < dialogue::option_count ? highlighted : 0;
    lists       = goes_on && lists && dialogue::ask_count(highlighted) != 0;
    chosen      = goes_on && chosen < dialogue::ask_count(highlighted) ? chosen : 0;
    looks_back  = goes_on && looks_back;
    was_active  = dialogue::is_active;
}

void on_update(float seconds)
{
    if (input::is_paused || player.is_down)
    {
        return;
    }
    follow_talk(message::is_open ? 0 : seconds);
    if (dialogue::is_active && !message::is_open && input::wheel != 0)
    {
        move_mark(input::wheel < 0);
    }
    lay_out();
    lit     = 0;
    clicked = -1;
    turns   = 0;
    if (dialogue::is_active && looks_back)
    {
        draw_history();
    }
    else if (dialogue::is_active)
    {
        draw_header();
        draw_panel();
        draw_signal();
        draw_footer();
        if (lists)
        {
            draw_list();
        }
        answer_click();
    }
    else if (dialogue::is_speaking && !input::menu_open)
    {
        draw_farewell();
    }
}
