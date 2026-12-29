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

float Unit()
{
    return ui::height / 400;
}

void Glowing(float x, float y, string words, uint colour)
{
    ui::text(x - 1, y, words, ui::faded(colour, glow_share));
    ui::text(x + 1, y, words, ui::faded(colour, glow_share));
    ui::text(x, y - 1, words, ui::faded(colour, glow_share));
    ui::text(x, y + 1, words, ui::faded(colour, glow_share));
    ui::text(x, y, words, colour);
}

void GlowingCentered(float x, float y, string words, uint colour)
{
    Glowing(x - ui::text_width(words) * 0.5, y, words, colour);
}

float GlowingTyped(float x, float y, float width, string words, uint letters, uint colour)
{
    ui::typed(x - 1, y, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x + 1, y, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x, y - 1, width, words, letters, ui::faded(colour, glow_share));
    ui::typed(x, y + 1, width, words, letters, ui::faded(colour, glow_share));
    return ui::typed(x, y, width, words, letters, colour);
}

float GlowingWrapped(float x, float y, float width, string words, uint colour)
{
    return GlowingTyped(x, y, width, words, words.length, colour);
}

string Fitted(string words, float width)
{
    float letter = ui::text_width("0");
    return ui::text_width(words) <= width ? words : words.part(0, int(math::maximum(width / letter - 1, 0))) + "~";
}

void Plate(float x, float y, float width, float height, float corner)
{
    ui::tiled("rust_plate", x, y, width, height, ui::height * rust_size, corner);
    ui::outline(x, y, width, height, corner, 2, 0x140a05f2);
    ui::outline(x + 2, y + 2, width - 4, height - 4, math::maximum(corner - 1, 0), 1, 0xf29e5259);
}

void Well(float x, float y, float width, float height, float corner)
{
    ui::cut(x, y, width, height, corner, glass);
    ui::tiled("scan_lines", x + corner * 0.3, y + corner * 0.3, width - corner * 0.6, height - corner * 0.6, scan_size);
    ui::outline(x, y, width, height, corner, 2, 0x000000e6);
    ui::outline(x - 1.5, y - 1.5, width + 3, height + 3, corner, 1, 0xffa85c40);
}

void Rivet(float x, float y)
{
    float size = math::maximum(3, Unit() * 0.9);
    ui::rounded(x - size * 0.5,  y - size * 0.5,  size,        size,        size * 0.5, 1, 0x1a0d05e6);
    ui::rounded(x - size * 0.35, y - size * 0.45, size * 0.45, size * 0.45, size * 0.2, 1, 0xffbf7380);
}

void Panel(float x, float y, float width, float height, float thickness)
{
    float corner = thickness * 1.6;
    Plate(x, y, width, height, corner);
    Well(x + thickness, y + thickness, width - thickness * 2, height - thickness * 2, corner * 0.6);
    Rivet(x + corner * 0.9,         y + thickness * 0.5);
    Rivet(x + width - corner * 0.9, y + thickness * 0.5);
    Rivet(x + corner * 0.9,         y + height - thickness * 0.5);
    Rivet(x + width - corner * 0.9, y + height - thickness * 0.5);
}

uint LampColour(uint index)
{
    return index % 3 == 0 ? purple : index % 3 == 1 ? green : pink;
}

void Lamp(float x, float y, float width, float height)
{
    uint  colour = LampColour(lit);
    lit++;
    float pulse = lit % 2 == 0 ? 0.75 + 0.25 * math::sin((clock * 2.4 + lit) * 57.3) : 1;
    ui::picture("soft_dot", x - width * 1.7, y - height * 0.6, width * 4.4, height * 2.2, ui::faded(colour, 0.35 * pulse));
    ui::rectangle(x, y, width, height, ui::faded(colour, pulse));
    ui::rectangle(x + width * 0.25, y + 1, width * 0.5, math::maximum(1, height * 0.3), ui::faded(0xffffffff, 0.55 * pulse));
}

void Vents(float x, float y, float width, float height, uint count)
{
    for (uint index = 0; index < count; index++)
    {
        ui::rectangle(x + index * width / count + 1, y,              width / count - 2, height, 0x0a0503f2);
        ui::rectangle(x + index * width / count + 1, y + height - 1, width / count - 2, 1,      0xffa6594d);
    }
}

void Pipe(float x, float y, float width, float height)
{
    ui::rectangle(x, y, width, height, 0x120f0ff2);
    ui::rectangle(x + width * 0.25, y, math::maximum(1, width * 0.18), height, 0x73666173);
    for (float ring = y + Unit() * 4; ring < y + height - Unit() * 2; ring += Unit() * 9)
    {
        ui::tiled("rust_plate", x - 2, ring, width + 4, Unit() * 1.6, ui::height * rust_size, 0, 0xd9d9d9ff);
    }
}

void Slot(float x, float y, float width, float height, bool live, bool shut)
{
    float corner = Unit() * 2.5;
    float size   = Unit() * 5.5;
    ui::cut(x, y, width, height, corner, live ? 0x05171ceb : 0x0a0806d9);
    if (live)
    {
        ui::outline(x - 2, y - 2, width + 4, height + 4, corner + 1, 5, ui::faded(blue, 0.18));
    }
    ui::outline(x, y, width, height, corner, live ? 1.6 : 1, live ? blue : ui::faded(shut ? shut_grey : orange, 0.45));
    ui::picture("arrow_mark", x + Unit() * 4, y + (height - size) * 0.5, size, size, live ? blue : shut ? shut_grey : orange);
}

void Chevrons(float x, float y, float width, float height, bool live)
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

uint Mixed(uint from, uint to, float share)
{
    uint colour = 0;
    for (uint shift = 0; shift < 32; shift += 8)
    {
        colour |= uint(math::round(math::mix(double((from >> shift) & 255), double((to >> shift) & 255), share))) << shift;
    }
    return colour;
}

uint Neon(float share)
{
    return share < 0.5 ? Mixed(purple, cactus, share * 2) : Mixed(cactus, pink, share * 2 - 1);
}

void NeonBar(float x, float y, float width, float height, double share)
{
    const int pieces = 40;
    ui::rectangle(x, y, width, height, 0x0000008c);
    for (int index = 0; index < pieces && index < share * pieces; index++)
    {
        float from  = math::round(x + index * width / pieces);
        float until = math::round(x + width * math::minimum((index + 1.0) / pieces, share));
        ui::rectangle(from, y, until - from, height, Neon((index + 0.5) / pieces));
    }
    ui::rectangle(x, y + height - 1, width, 1, ui::faded(purple_dim, 0.26));
}

void Veil(float share)
{
    ui::rectangle(0, 0, ui::width, ui::height, ui::faded(0x050303ff, share));
}

void TextRight(float right, float y, string words, uint colour)
{
    ui::text(right - ui::text_width(words), y, words, colour);
}

float Heading(float x, float y, float width, string words)
{
    ui::font = "cyberfall:font_mid";
    Glowing(x, y, Fitted(words.upper, width), pink_text);
    y += ui::line_height + Unit() * 1.5;
    ui::rectangle(x, y, width, 1, ui::faded(pink_text, 0.3));
    ui::font = "cyberfall:font_page";
    return y + Unit() * 4;
}

float Stat(float x, float y, float width, string name, string value, uint colour = cactus)
{
    ui::font = "cyberfall:font_page";
    ui::text(x, y, Fitted(name.upper, width - ui::text_width(value) - Unit() * 4), pink_pale);
    TextRight(x + width, y, value.upper, colour);
    return y + ui::line_height * 1.35;
}

float Note(float x, float y, float width, string words)
{
    ui::font = "cyberfall:font_page";
    return y + ui::wrapped(x, y, width, words, ui::faded(pink_pale, 0.8));
}

float RowHeight()
{
    return ui::line_height * 1.45;
}

bool ListRow(float x, float y, float width, string name, string value, bool live, uint colour = pink_pale)
{
    float height  = RowHeight();
    float middle  = y + (height - ui::line_height) * 0.5;
    bool  pointed = input::is_over(x - Unit() * 3, y, width + Unit() * 6, height);
    bool  clicked = input::is_clicked(x - Unit() * 3, y, width + Unit() * 6, height);
    if (live)
    {
        ui::rectangle(x - Unit() * 3, y + 1, width + Unit() * 6, height - 2, 0x14330f73);
        ui::rectangle(x - Unit() * 3, y + 1, 2, height - 2, cactus);
        Glowing(x, middle, Fitted(name, width - ui::text_width(value) - Unit() * 4), cactus);
    }
    else
    {
        ui::rectangle(x - Unit() * 3, y + 1, width + Unit() * 6, height - 2, pointed ? 0x1c401548 : 0);
        ui::text(x, middle, Fitted(name, width - ui::text_width(value) - Unit() * 4), colour);
    }
    TextRight(x + width, middle, value, live ? cactus : cactus_dim);
    if (clicked && live)
    {
        input::press("base:menu_select");
    }
    return clicked && !live;
}

void TurnWheel()
{
    if (input::wheel != 0)
    {
        input::press(input::wheel < 0 ? "base:menu_down" : "base:menu_up");
    }
}

uint FittingRows(float height)
{
    return uint(math::maximum(math::floor(height / RowHeight()), 1));
}

uint FirstRow(uint before, uint chosen, uint count, uint fitting)
{
    uint kept = count <= fitting ? 0 : uint(math::minimum(before, count - fitting));
    return chosen < kept ? chosen : chosen >= kept + fitting ? chosen + 1 - fitting : kept;
}

string KeysOf(string first, string second = "")
{
    return (ui::key(first) + (second == "" ? "" : ui::key(second))).upper;
}

void FlatPanel(float x, float y, float width, float height, uint inside, uint frame, float thickness)
{
    ui::rectangle(x, y, width, height, inside);
    ui::rectangle(x, y, width, thickness, frame);
    ui::rectangle(x, y + height - thickness, width, thickness, frame);
    ui::rectangle(x, y, thickness, height, frame);
    ui::rectangle(x + width - thickness, y, thickness, height, frame);
}
