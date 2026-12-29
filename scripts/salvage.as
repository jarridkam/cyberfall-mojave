const uint blue          = 0x4dd1ffff;
const uint blue_dim      = 0x2b7aa8ff;
const uint orange        = 0xff9438ff;
const uint purple        = 0xad5cffff;
const uint purple_dim    = 0x8f57dbff;
const uint green         = 0x5cff8cff;
const uint pink          = 0xff52c7ff;
const uint pink_text     = 0xff61c2ff;
const uint pink_text_dim = 0xa84585ff;
const uint pink_pale     = 0xffb8e0ff;
const uint cactus        = 0x73ff6bff;
const uint cactus_dim    = 0x459e45ff;
const uint shut_grey     = 0x756661ff;
const uint ink           = 0x050403ff;
const uint glass         = 0x090706ed;
const uint field_green   = 0x050f05d9;

const float rust_size  = 0.4267;
const float scan_size  = 96;
const float glow_share = 0.16;

float clock = 0;
uint  lit   = 0;

float unit()
{
    return ui::height / 400;
}

void glowing(float x, float y, string words, uint colour)
{
    ui::text(x - 1, y, words, ui::faded(colour, glow_share));
    ui::text(x + 1, y, words, ui::faded(colour, glow_share));
    ui::text(x, y - 1, words, ui::faded(colour, glow_share));
    ui::text(x, y + 1, words, ui::faded(colour, glow_share));
    ui::text(x, y, words, colour);
}

void glowing_centered(float x, float y, string words, uint colour)
{
    glowing(x - ui::text_width(words) * 0.5, y, words, colour);
}

float glowing_typed(float x, float y, float width, string words, uint letters, uint colour)
{
    ui::typed(x - 1, y, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x + 1, y, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x, y - 1, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x, y + 1, width, words, letters, ui::faded(colour, glow_share));
    return ui::typed(x, y, width, words, letters, colour);
}

float glowing_wrapped(float x, float y, float width, string words, uint colour)
{
    return glowing_typed(x, y, width, words, words.length, colour);
}

string fitted(string words, float width)
{
    float letter = ui::text_width("0");
    return ui::text_width(words) <= width ? words : words.part(0, int(math::maximum(width / letter - 1, 0))) + "~";
}

void plate(float x, float y, float width, float height, float corner)
{
    ui::tiled("rust_plate", x, y, width, height, ui::height * rust_size, corner);
    ui::outline(x, y, width, height, corner, 2, 0x140a05f2);
    ui::outline(x + 2, y + 2, width - 4, height - 4, math::maximum(corner - 1, 0), 1, 0xf29e5259);
}

void well(float x, float y, float width, float height, float corner)
{
    ui::cut(x, y, width, height, corner, glass);
    ui::tiled("scan_lines", x + corner * 0.3, y + corner * 0.3, width - corner * 0.6, height - corner * 0.6, scan_size);
    ui::outline(x, y, width, height, corner, 2, 0x000000e6);
    ui::outline(x - 1.5, y - 1.5, width + 3, height + 3, corner, 1, 0xffa85c40);
}

void rivet(float x, float y)
{
    float size = math::maximum(3, unit() * 0.9);
    ui::rounded(x - size * 0.5,  y - size * 0.5,  size,        size,        size * 0.5, 1, 0x1a0d05e6);
    ui::rounded(x - size * 0.35, y - size * 0.45, size * 0.45, size * 0.45, size * 0.2, 1, 0xffbf7380);
}

void panel(float x, float y, float width, float height, float thickness)
{
    float corner = thickness * 1.6;
    plate(x, y, width, height, corner);
    well(x + thickness, y + thickness, width - thickness * 2, height - thickness * 2, corner * 0.6);
    rivet(x + corner * 0.9,         y + thickness * 0.5);
    rivet(x + width - corner * 0.9, y + thickness * 0.5);
    rivet(x + corner * 0.9,         y + height - thickness * 0.5);
    rivet(x + width - corner * 0.9, y + height - thickness * 0.5);
}

uint lamp_colour(uint index)
{
    return index % 3 == 0 ? purple : index % 3 == 1 ? green : pink;
}

void lamp(float x, float y, float width, float height)
{
    uint  colour = lamp_colour(lit);
    lit++;
    float pulse = lit % 2 == 0 ? 0.75 + 0.25 * math::sin((clock * 2.4 + lit) * 57.3) : 1;
    ui::picture("soft_dot", x - width * 1.7, y - height * 0.6, width * 4.4, height * 2.2, ui::faded(colour, 0.35 * pulse));
    ui::rectangle(x, y, width, height, ui::faded(colour, pulse));
    ui::rectangle(x + width * 0.25, y + 1, width * 0.5, math::maximum(1, height * 0.3), ui::faded(0xffffffff, 0.55 * pulse));
}

void vents(float x, float y, float width, float height, uint count)
{
    for (uint index = 0; index < count; index++)
    {
        ui::rectangle(x + index * width / count + 1, y,              width / count - 2, height, 0x0a0503f2);
        ui::rectangle(x + index * width / count + 1, y + height - 1, width / count - 2, 1,      0xffa6594d);
    }
}

void pipe(float x, float y, float width, float height)
{
    ui::rectangle(x, y, width, height, 0x120f0ff2);
    ui::rectangle(x + width * 0.25, y, math::maximum(1, width * 0.18), height, 0x73666173);
    for (float ring = y + unit() * 4; ring < y + height - unit() * 2; ring += unit() * 9)
    {
        ui::tiled("rust_plate", x - 2, ring, width + 4, unit() * 1.6, ui::height * rust_size, 0, 0xd9d9d9ff);
    }
}

void slot(float x, float y, float width, float height, bool live, bool shut)
{
    float corner = unit() * 2.5;
    float size   = unit() * 5.5;
    ui::cut(x, y, width, height, corner, live ? 0x05171ceb : 0x0a0806d9);
    if (live)
    {
        ui::outline(x - 2, y - 2, width + 4, height + 4, corner + 1, 5, ui::faded(blue, 0.18));
    }
    ui::outline(x, y, width, height, corner, live ? 1.6 : 1, live ? blue : ui::faded(shut ? shut_grey : orange, 0.45));
    ui::picture("arrow_mark", x + unit() * 4, y + (height - size) * 0.5, size, size, live ? blue : shut ? shut_grey : orange);
}

void chevrons(float x, float y, float width, float height, bool live)
{
    for (uint index = 0; index < 3; index++)
    {
        float phase  = clock * 1.8 - index * 0.22 + 1;
        float share  = 0.35 + 0.65 * math::clamped(1 - math::absolute(phase - math::floor(phase) - 0.5) * 3, 0, 1);
        uint  colour = ui::faded(index == 0 ? purple : index == 1 ? 0xd657e3ff : pink, live ? share : share * 0.7);
        float left   = x + index * width / 3;
        ui::line(left,                y,                left + width * 0.23, y + height * 0.5, 2, colour);
        ui::line(left + width * 0.23, y + height * 0.5, left,                y + height,       2, colour);
    }
}

uint mixed(uint from, uint to, float share)
{
    uint colour = 0;
    for (uint shift = 0; shift < 32; shift += 8)
    {
        colour |= uint(math::round(math::mix(double((from >> shift) & 255), double((to >> shift) & 255), share))) << shift;
    }
    return colour;
}

uint neon(float share)
{
    return share < 0.5 ? mixed(purple, cactus, share * 2) : mixed(cactus, pink, share * 2 - 1);
}

void neon_bar(float x, float y, float width, float height, double share)
{
    const int pieces = 40;
    ui::rectangle(x, y, width, height, 0x0000008c);
    for (int index = 0; index < pieces && index < share * pieces; index++)
    {
        float from  = math::round(x + index * width / pieces);
        float until = math::round(x + width * math::minimum((index + 1.0) / pieces, share));
        ui::rectangle(from, y, until - from, height, neon((index + 0.5) / pieces));
    }
    ui::rectangle(x, y + height - 1, width, 1, ui::faded(purple_dim, 0.26));
}

void veil(float share)
{
    ui::rectangle(0, 0, ui::width, ui::height, ui::faded(0x050303ff, share));
}

void text_right(float right, float y, string words, uint colour)
{
    ui::text(right - ui::text_width(words), y, words, colour);
}

float heading(float x, float y, float width, string words)
{
    ui::font = "cyberfall:font_mid";
    glowing(x, y, fitted(words.upper, width), pink_text);
    y += ui::line_height + unit() * 1.5;
    ui::rectangle(x, y, width, 1, ui::faded(pink_text, 0.3));
    ui::font = "cyberfall:font_page";
    return y + unit() * 4;
}

float stat(float x, float y, float width, string name, string value, uint colour = cactus)
{
    ui::font = "cyberfall:font_page";
    ui::text(x, y, fitted(name.upper, width - ui::text_width(value) - unit() * 4), pink_pale);
    text_right(x + width, y, value.upper, colour);
    return y + ui::line_height * 1.35;
}

float note(float x, float y, float width, string words)
{
    ui::font = "cyberfall:font_page";
    return y + ui::wrapped(x, y, width, words, ui::faded(pink_pale, 0.8));
}

float row_height()
{
    return ui::line_height * 1.45;
}

bool list_row(float x, float y, float width, string name, string value, bool live, uint colour = pink_pale)
{
    float height  = row_height();
    float middle  = y + (height - ui::line_height) * 0.5;
    bool  pointed = input::is_over(x - unit() * 3, y, width + unit() * 6, height);
    bool  clicked = input::is_clicked(x - unit() * 3, y, width + unit() * 6, height);
    if (live)
    {
        ui::rectangle(x - unit() * 3, y + 1, width + unit() * 6, height - 2, 0x14330f73);
        ui::rectangle(x - unit() * 3, y + 1, 2, height - 2, cactus);
        glowing(x, middle, fitted(name, width - ui::text_width(value) - unit() * 4), cactus);
    }
    else
    {
        ui::rectangle(x - unit() * 3, y + 1, width + unit() * 6, height - 2, pointed ? 0x1c401548 : 0);
        ui::text(x, middle, fitted(name, width - ui::text_width(value) - unit() * 4), colour);
    }
    text_right(x + width, middle, value, live ? cactus : cactus_dim);
    if (clicked && live)
    {
        input::press("base:menu_select");
    }
    return clicked && !live;
}

void turn_wheel()
{
    if (input::wheel != 0)
    {
        input::press(input::wheel < 0 ? "base:menu_down" : "base:menu_up");
    }
}

uint fitting_rows(float height)
{
    return uint(math::maximum(math::floor(height / row_height()), 1));
}

uint first_row(uint before, uint chosen, uint count, uint fitting)
{
    uint kept = count <= fitting ? 0 : uint(math::minimum(before, count - fitting));
    return chosen < kept ? chosen : chosen >= kept + fitting ? chosen + 1 - fitting : kept;
}

string keys_of(string first, string second = "")
{
    return (ui::key(first) + (second == "" ? "" : ui::key(second))).upper;
}

void flat_panel(float x, float y, float width, float height, uint inside, uint frame, float thickness)
{
    ui::rectangle(x, y, width, height, inside);
    ui::rectangle(x, y, width, thickness, frame);
    ui::rectangle(x, y + height - thickness, width, thickness, frame);
    ui::rectangle(x, y, thickness, height, frame);
    ui::rectangle(x + width - thickness, y, thickness, height, frame);
}
