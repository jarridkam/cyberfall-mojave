#include "salvage.as"

uint chosen   = 0;
uint top_row  = 0;
bool own_side = false;
bool was_open = false;

Object ShownHolder()
{
    return own_side ? player : Inventory::other;
}

void MoveChosen(int64 count)
{
    if (own_side)
    {
        Inventory::Give(chosen, count);
    }
    else
    {
        Inventory::Take(chosen, count);
    }
}

bool IsHidden(uint index)
{
    return Trade::is_open && index < ShownHolder().items.size && ShownHolder().items[index].prototype == Trade::money;
}

void StepChosen(uint step)
{
    uint size = ShownHolder().items.size;
    chosen = size == 0 ? 0 : (chosen + step) % size;
    if (size > 1 && IsHidden(chosen))
    {
        chosen = (chosen + (step == 0 ? 1 : step)) % size;
    }
}

int64 PriceAt(uint index, bool selling)
{
    return selling ? Trade::Worth(index) : Trade::Cost(index);
}

string ObjectionAt(uint index, bool selling)
{
    return selling ? Trade::WhyNotSell(index) : Trade::WhyNotBuy(index);
}

void MendChosen()
{
    if (Trade::is_open)
    {
        Trade::Mend(chosen);
    }
    else
    {
        Inventory::Mend(chosen);
    }
}

string WearMark(ItemStack stack)
{
    return stack.wear < 0.005 ? "" : "  " + Math::Floor((1 - stack.wear) * 100 + 0.5) + "%";
}

string WornMark(uint index)
{
    return Inventory::IsWorn(index) ? "  (worn)" : "";
}

void OnActionPressed(Content::Action action)
{
    uint size = ShownHolder().items.size;
    if (!Inventory::is_open || !was_open || !Inventory::other.exists)
    {
        return;
    }
    if ((action == "base:menu_up" || action == "base:menu_down") && size != 0)
    {
        StepChosen(action == "base:menu_down" ? 1 : size - 1);
        Sound::Play("sound:tick");
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        own_side = action == "base:menu_left";
        chosen   = 0;
        StepChosen(0);
        Sound::Play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        MoveChosen(1);
    }
    else if (action == "base:menu_action_three" && chosen < size)
    {
        MoveChosen(ShownHolder().items[chosen].count);
    }
    else if (action == "base:menu_action_four" && !Trade::is_open)
    {
        Inventory::TakeAll();
    }
    else if (action == "base:menu_action_five" && own_side)
    {
        MendChosen();
    }
}

string TitleOf(Object holder)
{
    return holder == player ? "YOU" : Trade::is_open ? Trade::partner.name.upper : (Inventory::other.is_private ? "STEAL: " : "SEARCH: ") + Inventory::other.name.upper;
}

string BesideTitle(Object holder)
{
    return Trade::is_open ? "" + Trade::Coins(holder) + " " + Trade::money.name.upper : holder == player || !Inventory::other.is_private ? "" : Player::is_watched ? "SOMEBODY IS WATCHING" : "NOT YOURS";
}

string Details()
{
    if (chosen >= ShownHolder().items.size || IsHidden(chosen))
    {
        return "";
    }
    Content::Prototype kind = ShownHolder().items[chosen].prototype;
    return kind.name.upper + "   VALUE " + kind.item.value + "   WEIGHT " + Text::Fixed(kind.item.weight, 1) + "   " + (kind.weapon.exists ? "WEAPON" : kind.garment.exists ? "CLOTHING" : kind.remedy.exists ? "MEDICAL" : "GOODS");
}

void DrawSide(Object holder, bool live, float x, float y, float width, float height)
{
    float u       = Unit();
    float inner   = u * 8;
    uint  size    = holder.items.size;
    uint  shown   = 0;
    int   clicked = -1;
    FlatPanel(x, y, width, height, 0x08050de6, live ? pink : Ui::Faded(pink_text_dim, 0.6), 2);
    x     += inner;
    width -= inner * 2;
    Ui::font = "cyberfall:font_mid";
    float beside = Ui::TextWidth(BesideTitle(holder));
    TextRight(x + width, y + u * 8, BesideTitle(holder), Trade::is_open ? cactus : Player::is_watched ? pink : pink_text_dim);
    Ui::font = "cyberfall:font_big";
    if (live)
    {
        Glowing(x, y + u * 5, Fitted(TitleOf(holder), width - beside - u * 6), pink);
    }
    else
    {
        Ui::Text(x, y + u * 5, Fitted(TitleOf(holder), width - beside - u * 6), pink_text_dim);
    }
    Ui::Rectangle(x, y + u * 21, width, 1, Ui::Faded(pink_text, 0.35));
    if (live)
    {
        string refusal = Trade::is_open && !IsHidden(chosen) ? ObjectionAt(chosen, own_side) : "";
        Ui::font = "cyberfall:font_page";
        Ui::Text(x, y + height - u * 13, Fitted((refusal != "" ? refusal : Details()).upper, width), refusal != "" ? pink : cactus);
    }
    Ui::font = "cyberfall:font_mid";
    height  -= u * 41;
    y       += u * 24;
    uint fits  = FittingRows(height);
    uint first = live ? FirstRow(top_row, chosen, size, fits) : 0;
    top_row = live ? first : top_row;
    for (uint index = first; index < size && shown < fits; index++)
    {
        ItemStack stack = holder.items[index];
        if (Trade::is_open && stack.prototype == Trade::money)
        {
            continue;
        }
        string value = Trade::is_open ? "" + PriceAt(index, holder == player) : stack.count > 1 ? "x" + stack.count : "";
        string words = stack.prototype.name.upper + (Trade::is_open && stack.count > 1 ? " x" + stack.count : "") + (holder == player ? WornMark(index).upper : "") + WearMark(stack) + (stack.stolen ? "  (STOLEN)" : "");
        if (ListRow(x + u * 3, y, width - u * 6, words, value, live && index == chosen, Trade::is_open && ObjectionAt(index, holder == player) != "" ? pink_text_dim : pink_pale))
        {
            clicked = index;
        }
        y += RowHeight();
        shown++;
    }
    if (shown == 0)
    {
        Ui::Text(x, y + u * 2, "EMPTY", pink_text_dim);
    }
    if (clicked >= 0)
    {
        top_row  = first;
        own_side = holder == player;
        chosen   = clicked;
        Sound::Play("sound:tick");
    }
}

string MendingHelp()
{
    if (!own_side || chosen >= player.items.size || player.items[chosen].wear < 0.005)
    {
        return "";
    }
    if (Trade::is_open)
    {
        return Trade::partner.trade.mends ? "   " + KeysOf("base:menu_action_five") + " REPAIR FOR " + Trade::MendingCost(chosen) : "";
    }
    return Inventory::MendedWith(chosen).exists ? "   " + KeysOf("base:menu_action_five") + " REPAIR" : "";
}

string Help()
{
    return KeysOf("base:menu_select") + (Trade::is_open ? (own_side ? " SELL" : " BUY") : own_side ? " PUT" : Inventory::other.is_private ? " STEAL" : " TAKE")
         + "   " + KeysOf("base:menu_action_three") + " STACK"
         + (Trade::is_open ? "" : "   " + KeysOf("base:menu_action_four") + (Inventory::other.is_private ? " STEAL ALL" : " TAKE ALL"))
         + MendingHelp()
         + "   " + KeysOf("base:menu_left", "base:menu_right") + " SIDE   " + KeysOf("base:menu_back") + " LEAVE";
}

void DrawWindow()
{
    float u      = Unit();
    float gap    = u * 7;
    float width  = (Math::Minimum(Ui::width * 0.9, Ui::height * 1.56) - gap) * 0.5;
    float height = Ui::height * 0.64;
    float y      = (Ui::height - height) * 0.46;
    Veil(0.45);
    DrawSide(player,           own_side,  Ui::width * 0.5 - gap * 0.5 - width, y, width, height);
    DrawSide(Inventory::other, !own_side, Ui::width * 0.5 + gap * 0.5,         y, width, height);
    Ui::font = "cyberfall:font_page";
    float wide = Ui::TextWidth(Help());
    Ui::Rectangle(Ui::width * 0.5 - wide * 0.5 - u * 6, y + height + gap, wide + u * 12, Ui::line_height + u * 6, 0x08050de6);
    Ui::Help(Ui::width * 0.5 - wide * 0.5, y + height + gap + u * 3, Help(), pink_text_dim, cactus);
}

void OnUpdate(float seconds)
{
    clock += seconds;
    if (Inventory::is_open && !was_open)
    {
        own_side = false;
        chosen   = 0;
        top_row  = 0;
    }
    was_open = Inventory::is_open;
    if (!was_open || !Inventory::other.exists || Input::is_paused)
    {
        return;
    }
    chosen = Math::Maximum(Math::Minimum(chosen, int64(ShownHolder().items.size) - 1), 0);
    if (IsHidden(chosen))
    {
        StepChosen(0);
    }
    TurnWheel();
    DrawWindow();
}
