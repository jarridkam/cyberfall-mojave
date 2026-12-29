#include "salvage.as"

uint chosen   = 0;
uint top_row  = 0;
bool own_side = false;
bool was_open = false;

object ShownHolder()
{
    return own_side ? player : inventory::other;
}

void MoveChosen(int64 count)
{
    if (own_side)
    {
        inventory::give(chosen, count);
    }
    else
    {
        inventory::take(chosen, count);
    }
}

bool IsHidden(uint index)
{
    return trade::is_open && index < ShownHolder().items.size && ShownHolder().items[index].prototype == trade::money;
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
    return selling ? trade::worth(index) : trade::cost(index);
}

string ObjectionAt(uint index, bool selling)
{
    return selling ? trade::why_not_sell(index) : trade::why_not_buy(index);
}

void MendChosen()
{
    if (trade::is_open)
    {
        trade::mend(chosen);
    }
    else
    {
        inventory::mend(chosen);
    }
}

string WearMark(item_stack stack)
{
    return stack.wear < 0.005 ? "" : "  " + math::floor((1 - stack.wear) * 100 + 0.5) + "%";
}

string WornMark(uint index)
{
    return inventory::is_worn(index) ? "  (worn)" : "";
}

void on_action_pressed(content::action action)
{
    uint size = ShownHolder().items.size;
    if (!inventory::is_open || !was_open || !inventory::other.exists)
    {
        return;
    }
    if ((action == "base:menu_up" || action == "base:menu_down") && size != 0)
    {
        StepChosen(action == "base:menu_down" ? 1 : size - 1);
        sound::play("sound:tick");
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        own_side = action == "base:menu_left";
        chosen   = 0;
        StepChosen(0);
        sound::play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        MoveChosen(1);
    }
    else if (action == "base:menu_action_three" && chosen < size)
    {
        MoveChosen(ShownHolder().items[chosen].count);
    }
    else if (action == "base:menu_action_four" && !trade::is_open)
    {
        inventory::take_all();
    }
    else if (action == "base:menu_action_five" && own_side)
    {
        MendChosen();
    }
}

string TitleOf(object holder)
{
    return holder == player ? "YOU" : trade::is_open ? trade::partner.name.upper : (inventory::other.is_private ? "STEAL: " : "SEARCH: ") + inventory::other.name.upper;
}

string BesideTitle(object holder)
{
    return trade::is_open ? "" + trade::coins(holder) + " " + trade::money.name.upper : holder == player || !inventory::other.is_private ? "" : player::is_watched ? "SOMEBODY IS WATCHING" : "NOT YOURS";
}

string Details()
{
    if (chosen >= ShownHolder().items.size || IsHidden(chosen))
    {
        return "";
    }
    content::prototype kind = ShownHolder().items[chosen].prototype;
    return kind.name.upper + "   VALUE " + kind.item.value + "   WEIGHT " + text::fixed(kind.item.weight, 1) + "   " + (kind.weapon.exists ? "WEAPON" : kind.garment.exists ? "CLOTHING" : kind.remedy.exists ? "MEDICAL" : "GOODS");
}

void DrawSide(object holder, bool live, float x, float y, float width, float height)
{
    float u       = Unit();
    float inner   = u * 8;
    uint  size    = holder.items.size;
    uint  shown   = 0;
    int   clicked = -1;
    FlatPanel(x, y, width, height, 0x08050de6, live ? pink : ui::faded(pink_text_dim, 0.6), 2);
    x     += inner;
    width -= inner * 2;
    ui::font = "cyberfall:font_mid";
    float beside = ui::text_width(BesideTitle(holder));
    TextRight(x + width, y + u * 8, BesideTitle(holder), trade::is_open ? cactus : player::is_watched ? pink : pink_text_dim);
    ui::font = "cyberfall:font_big";
    if (live)
    {
        Glowing(x, y + u * 5, Fitted(TitleOf(holder), width - beside - u * 6), pink);
    }
    else
    {
        ui::text(x, y + u * 5, Fitted(TitleOf(holder), width - beside - u * 6), pink_text_dim);
    }
    ui::rectangle(x, y + u * 21, width, 1, ui::faded(pink_text, 0.35));
    if (live)
    {
        string refusal = trade::is_open && !IsHidden(chosen) ? ObjectionAt(chosen, own_side) : "";
        ui::font = "cyberfall:font_page";
        ui::text(x, y + height - u * 13, Fitted((refusal != "" ? refusal : Details()).upper, width), refusal != "" ? pink : cactus);
    }
    ui::font = "cyberfall:font_mid";
    height  -= u * 41;
    y       += u * 24;
    uint fits  = FittingRows(height);
    uint first = live ? FirstRow(top_row, chosen, size, fits) : 0;
    top_row = live ? first : top_row;
    for (uint index = first; index < size && shown < fits; index++)
    {
        item_stack stack = holder.items[index];
        if (trade::is_open && stack.prototype == trade::money)
        {
            continue;
        }
        string value = trade::is_open ? "" + PriceAt(index, holder == player) : stack.count > 1 ? "x" + stack.count : "";
        string words = stack.prototype.name.upper + (trade::is_open && stack.count > 1 ? " x" + stack.count : "") + (holder == player ? WornMark(index).upper : "") + WearMark(stack) + (stack.stolen ? "  (STOLEN)" : "");
        if (ListRow(x + u * 3, y, width - u * 6, words, value, live && index == chosen, trade::is_open && ObjectionAt(index, holder == player) != "" ? pink_text_dim : pink_pale))
        {
            clicked = index;
        }
        y += RowHeight();
        shown++;
    }
    if (shown == 0)
    {
        ui::text(x, y + u * 2, "EMPTY", pink_text_dim);
    }
    if (clicked >= 0)
    {
        top_row  = first;
        own_side = holder == player;
        chosen   = clicked;
        sound::play("sound:tick");
    }
}

string MendingHelp()
{
    if (!own_side || chosen >= player.items.size || player.items[chosen].wear < 0.005)
    {
        return "";
    }
    if (trade::is_open)
    {
        return trade::partner.trade.mends ? "   " + KeysOf("base:menu_action_five") + " REPAIR FOR " + trade::mending_cost(chosen) : "";
    }
    return inventory::mended_with(chosen).exists ? "   " + KeysOf("base:menu_action_five") + " REPAIR" : "";
}

string Help()
{
    return KeysOf("base:menu_select") + (trade::is_open ? (own_side ? " SELL" : " BUY") : own_side ? " PUT" : inventory::other.is_private ? " STEAL" : " TAKE")
         + "   " + KeysOf("base:menu_action_three") + " STACK"
         + (trade::is_open ? "" : "   " + KeysOf("base:menu_action_four") + (inventory::other.is_private ? " STEAL ALL" : " TAKE ALL"))
         + MendingHelp()
         + "   " + KeysOf("base:menu_left", "base:menu_right") + " SIDE   " + KeysOf("base:menu_back") + " LEAVE";
}

void DrawWindow()
{
    float u      = Unit();
    float gap    = u * 7;
    float width  = (math::minimum(ui::width * 0.9, ui::height * 1.56) - gap) * 0.5;
    float height = ui::height * 0.64;
    float y      = (ui::height - height) * 0.46;
    Veil(0.45);
    DrawSide(player,           own_side,  ui::width * 0.5 - gap * 0.5 - width, y, width, height);
    DrawSide(inventory::other, !own_side, ui::width * 0.5 + gap * 0.5,         y, width, height);
    ui::font = "cyberfall:font_page";
    float wide = ui::text_width(Help());
    ui::rectangle(ui::width * 0.5 - wide * 0.5 - u * 6, y + height + gap, wide + u * 12, ui::line_height + u * 6, 0x08050de6);
    ui::help(ui::width * 0.5 - wide * 0.5, y + height + gap + u * 3, Help(), pink_text_dim, cactus);
}

void on_update(float seconds)
{
    clock += seconds;
    if (inventory::is_open && !was_open)
    {
        own_side = false;
        chosen   = 0;
        top_row  = 0;
    }
    was_open = inventory::is_open;
    if (!was_open || !inventory::other.exists || input::is_paused)
    {
        return;
    }
    chosen = math::maximum(math::minimum(chosen, int64(ShownHolder().items.size) - 1), 0);
    if (IsHidden(chosen))
    {
        StepChosen(0);
    }
    TurnWheel();
    DrawWindow();
}
