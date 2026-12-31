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
    return Ui::height / 400;
}

void Glowing(float x, float y, string words, uint colour)
{
    Ui::Text(x - 1, y, words, Ui::Faded(colour, glow_share));
    Ui::Text(x + 1, y, words, Ui::Faded(colour, glow_share));
    Ui::Text(x, y - 1, words, Ui::Faded(colour, glow_share));
    Ui::Text(x, y + 1, words, Ui::Faded(colour, glow_share));
    Ui::Text(x, y, words, colour);
}

void GlowingCentered(float x, float y, string words, uint colour)
{
    Glowing(x - Ui::TextWidth(words) * 0.5, y, words, colour);
}

float GlowingTyped(float x, float y, float width, string words, uint letters, uint colour)
{
    Ui::Typed(x - 1, y, width, words, letters, Ui::Faded(colour, glow_share));
    Ui::Typed(x + 1, y, width, words, letters, Ui::Faded(colour, glow_share));
    Ui::Typed(x, y - 1, width, words, letters, Ui::Faded(colour, glow_share));
    Ui::Typed(x, y + 1, width, words, letters, Ui::Faded(colour, glow_share));
    return Ui::Typed(x, y, width, words, letters, colour);
}

float GlowingWrapped(float x, float y, float width, string words, uint colour)
{
    return GlowingTyped(x, y, width, words, words.length, colour);
}

string Fitted(string words, float width)
{
    if (Ui::TextWidth(words) <= width)
    {
        return words;
    }
    uint kept = uint(Math::Maximum(words.length * width / Ui::TextWidth(words), 0));
    while (kept > 0 && Ui::TextWidth(words.Part(0, kept) + "..") > width)
    {
        kept--;
    }
    return words.Part(0, kept) + "..";
}

void Plate(float x, float y, float width, float height, float corner)
{
    Ui::Tiled("rust_plate", x, y, width, height, Ui::height * rust_size, corner);
    Ui::Outline(x, y, width, height, corner, 2, 0x140a05f2);
    Ui::Outline(x + 2, y + 2, width - 4, height - 4, Math::Maximum(corner - 1, 0), 1, 0xf29e5259);
}

void Well(float x, float y, float width, float height, float corner)
{
    Ui::Cut(x, y, width, height, corner, glass);
    Ui::Tiled("scan_lines", x + corner * 0.3, y + corner * 0.3, width - corner * 0.6, height - corner * 0.6, scan_size);
    Ui::Outline(x, y, width, height, corner, 2, 0x000000e6);
    Ui::Outline(x - 1.5, y - 1.5, width + 3, height + 3, corner, 1, 0xffa85c40);
}

void Rivet(float x, float y)
{
    float size = Math::Maximum(3, Unit() * 0.9);
    Ui::Rounded(x - size * 0.5,  y - size * 0.5,  size,        size,        size * 0.5, 1, 0x1a0d05e6);
    Ui::Rounded(x - size * 0.35, y - size * 0.45, size * 0.45, size * 0.45, size * 0.2, 1, 0xffbf7380);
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
    float pulse = lit % 2 == 0 ? 0.75 + 0.25 * Math::Sin((clock * 2.4 + lit) * 57.3) : 1;
    Ui::Picture("soft_dot", x - width * 1.7, y - height * 0.6, width * 4.4, height * 2.2, Ui::Faded(colour, 0.35 * pulse));
    Ui::Rectangle(x, y, width, height, Ui::Faded(colour, pulse));
    Ui::Rectangle(x + width * 0.25, y + 1, width * 0.5, Math::Maximum(1, height * 0.3), Ui::Faded(0xffffffff, 0.55 * pulse));
}

void Vents(float x, float y, float width, float height, uint count)
{
    for (uint index = 0; index < count; index++)
    {
        Ui::Rectangle(x + index * width / count + 1, y,              width / count - 2, height, 0x0a0503f2);
        Ui::Rectangle(x + index * width / count + 1, y + height - 1, width / count - 2, 1,      0xffa6594d);
    }
}

void Pipe(float x, float y, float width, float height)
{
    Ui::Rectangle(x, y, width, height, 0x120f0ff2);
    Ui::Rectangle(x + width * 0.25, y, Math::Maximum(1, width * 0.18), height, 0x73666173);
    for (float ring = y + Unit() * 4; ring < y + height - Unit() * 2; ring += Unit() * 9)
    {
        Ui::Tiled("rust_plate", x - 2, ring, width + 4, Unit() * 1.6, Ui::height * rust_size, 0, 0xd9d9d9ff);
    }
}

void Slot(float x, float y, float width, float height, bool live, bool shut)
{
    float corner = Unit() * 2.5;
    float size   = Unit() * 5.5;
    Ui::Cut(x, y, width, height, corner, live ? 0x05171ceb : 0x0a0806d9);
    if (live)
    {
        Ui::Outline(x - 2, y - 2, width + 4, height + 4, corner + 1, 5, Ui::Faded(blue, 0.18));
    }
    Ui::Outline(x, y, width, height, corner, live ? 1.6 : 1, live ? blue : Ui::Faded(shut ? shut_grey : orange, 0.45));
    Ui::Picture("arrow_mark", x + Unit() * 4, y + (height - size) * 0.5, size, size, live ? blue : shut ? shut_grey : orange);
}

void Chevrons(float x, float y, float width, float height, bool live)
{
    for (uint index = 0; index < 3; index++)
    {
        float phase  = clock * 1.8 - index * 0.22 + 1;
        float share  = 0.35 + 0.65 * Math::Clamped(1 - Math::Absolute(phase - Math::Floor(phase) - 0.5) * 3, 0, 1);
        uint  colour = Ui::Faded(index == 0 ? purple : index == 1 ? 0xd657e3ff : pink, live ? share : share * 0.7);
        float left   = x + index * width / 3;
        Ui::Line(left,                y,                left + width * 0.23, y + height * 0.5, 2, colour);
        Ui::Line(left + width * 0.23, y + height * 0.5, left,                y + height,       2, colour);
    }
}

uint Mixed(uint from, uint to, float share)
{
    uint colour = 0;
    for (uint shift = 0; shift < 32; shift += 8)
    {
        colour |= uint(Math::Round(Math::Mix(double((from >> shift) & 255), double((to >> shift) & 255), share))) << shift;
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
    Ui::Rectangle(x, y, width, height, 0x0000008c);
    for (int index = 0; index < pieces && index < share * pieces; index++)
    {
        float from  = Math::Round(x + index * width / pieces);
        float until = Math::Round(x + width * Math::Minimum((index + 1.0) / pieces, share));
        Ui::Rectangle(from, y, until - from, height, Neon((index + 0.5) / pieces));
    }
    Ui::Rectangle(x, y + height - 1, width, 1, Ui::Faded(purple_dim, 0.26));
}

void Veil(float share)
{
    Ui::Rectangle(0, 0, Ui::width, Ui::height, Ui::Faded(0x050303ff, share));
}

void TextRight(float right, float y, string words, uint colour)
{
    Ui::Text(right - Ui::TextWidth(words), y, words, colour);
}

float Heading(float x, float y, float width, string words)
{
    Ui::font = "cyberfall:font_mid";
    Glowing(x, y, Fitted(words.upper, width), pink_text);
    y += Ui::line_height + Unit() * 1.5;
    Ui::Rectangle(x, y, width, 1, Ui::Faded(pink_text, 0.3));
    Ui::font = "cyberfall:font_page";
    return y + Unit() * 4;
}

float Stat(float x, float y, float width, string name, string value, uint colour = cactus)
{
    Ui::font = "cyberfall:font_page";
    Ui::Text(x, y, Fitted(name.upper, width - Ui::TextWidth(value) - Unit() * 4), pink_pale);
    TextRight(x + width, y, value.upper, colour);
    return y + Ui::line_height * 1.35;
}

float Note(float x, float y, float width, string words)
{
    Ui::font = "cyberfall:font_page";
    return y + Ui::Wrapped(x, y, width, words, Ui::Faded(pink_pale, 0.8));
}

float RowHeight()
{
    return Ui::line_height * 1.45;
}

bool ListRow(float x, float y, float width, string name, string value, bool live, uint colour = pink_pale)
{
    float height  = RowHeight();
    float middle  = y + (height - Ui::line_height) * 0.5;
    bool  pointed = Input::IsOver(x - Unit() * 3, y, width + Unit() * 6, height);
    bool  clicked = Input::IsClicked(x - Unit() * 3, y, width + Unit() * 6, height);
    if (live)
    {
        Ui::Rectangle(x - Unit() * 3, y + 1, width + Unit() * 6, height - 2, 0x14330f73);
        Ui::Rectangle(x - Unit() * 3, y + 1, 2, height - 2, cactus);
        Glowing(x, middle, Fitted(name, width - Ui::TextWidth(value) - Unit() * 4), cactus);
    }
    else
    {
        Ui::Rectangle(x - Unit() * 3, y + 1, width + Unit() * 6, height - 2, pointed ? 0x1c401548 : 0);
        Ui::Text(x, middle, Fitted(name, width - Ui::TextWidth(value) - Unit() * 4), colour);
    }
    TextRight(x + width, middle, value, live ? cactus : cactus_dim);
    if (clicked && live)
    {
        Input::Press("base:menu_select");
    }
    return clicked && !live;
}

void TurnWheel()
{
    if (Input::wheel != 0)
    {
        Input::Press(Input::wheel < 0 ? "base:menu_down" : "base:menu_up");
    }
}

uint FittingRows(float height)
{
    return uint(Math::Maximum(Math::Floor(height / RowHeight()), 1));
}

uint FirstRow(uint before, uint chosen, uint count, uint fitting)
{
    uint kept = count <= fitting ? 0 : uint(Math::Minimum(before, count - fitting));
    return chosen < kept ? chosen : chosen >= kept + fitting ? chosen + 1 - fitting : kept;
}

string KeysOf(string first, string second = "")
{
    return (Ui::Key(first) + (second == "" ? "" : Ui::Key(second))).upper;
}

void FlatPanel(float x, float y, float width, float height, uint inside, uint frame, float thickness)
{
    Ui::Rectangle(x, y, width, height, inside);
    Ui::Rectangle(x, y, width, thickness, frame);
    Ui::Rectangle(x, y + height - thickness, width, thickness, frame);
    Ui::Rectangle(x, y, thickness, height, frame);
    Ui::Rectangle(x + width - thickness, y, thickness, height, frame);
}
