#include "salvage.as"

uint chosen   = 0;
uint top_row  = 0;
bool own_side = false;
bool was_open = false;

object shown_holder()
{
    return own_side ? player : inventory::other;
}

void move_chosen(int64 count)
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

bool is_hidden(uint index)
{
    return trade::is_open && index < shown_holder().items.size && shown_holder().items[index].prototype == trade::money;
}

void step_chosen(uint step)
{
    uint size = shown_holder().items.size;
    chosen = size == 0 ? 0 : (chosen + step) % size;
    if (size > 1 && is_hidden(chosen))
    {
        chosen = (chosen + (step == 0 ? 1 : step)) % size;
    }
}

int64 price_at(uint index, bool selling)
{
    return selling ? trade::worth(index) : trade::cost(index);
}

string objection_at(uint index, bool selling)
{
    return selling ? trade::why_not_sell(index) : trade::why_not_buy(index);
}

void mend_chosen()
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

string wear_mark(item_stack stack)
{
    return stack.wear < 0.005 ? "" : "  " + math::floor((1 - stack.wear) * 100 + 0.5) + "%";
}

string worn_mark(uint index)
{
    return inventory::is_worn(index) ? "  (worn)" : "";
}

void on_action_pressed(content::action action)
{
    uint size = shown_holder().items.size;
    if (!inventory::is_open || !was_open || !inventory::other.exists)
    {
        return;
    }
    if ((action == "base:menu_up" || action == "base:menu_down") && size != 0)
    {
        step_chosen(action == "base:menu_down" ? 1 : size - 1);
        sound::play("sound:tick");
    }
    else if (action == "base:menu_left" || action == "base:menu_right")
    {
        own_side = action == "base:menu_right";
        chosen   = 0;
        step_chosen(0);
        sound::play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        move_chosen(1);
    }
    else if (action == "base:menu_action_three" && chosen < size)
    {
        move_chosen(shown_holder().items[chosen].count);
    }
    else if (action == "base:menu_action_four" && !trade::is_open)
    {
        inventory::take_all();
    }
    else if (action == "base:menu_action_five" && own_side)
    {
        mend_chosen();
    }
}

string title()
{
    return trade::is_open ? "TRADE: " + trade::partner.name.upper : (inventory::other.is_private ? "STEAL: " : "SEARCH: ") + inventory::other.name.upper;
}

string column_title(object holder)
{
    return (holder == player ? "YOU" : trade::is_open ? "FOR SALE" : "CONTENTS") + (trade::is_open ? "   " + trade::coins(holder) + " " + trade::money.name.upper : "");
}

void draw_column(object holder, bool live, float x, float y, float width, float height)
{
    float u       = unit();
    uint  size    = holder.items.size;
    uint  shown   = 0;
    int   clicked = -1;
    ui::font = "cyberfall:font_mid";
    if (live)
    {
        glowing(x, y, column_title(holder), pink);
    }
    else
    {
        ui::text(x, y, column_title(holder), pink_text_dim);
    }
    y      += ui::line_height + u * 1.5;
    height -= ui::line_height + u * 4;
    ui::rectangle(x, y, width, 1, ui::faded(pink_text, 0.35));
    y      += u * 2.5;
    uint fits  = fitting_rows(height);
    uint first = live ? first_row(top_row, chosen, size, fits) : 0;
    top_row = live ? first : top_row;
    for (uint index = first; index < size && shown < fits; index++)
    {
        item_stack stack = holder.items[index];
        if (trade::is_open && stack.prototype == trade::money)
        {
            continue;
        }
        string value = trade::is_open ? "" + price_at(index, holder == player) : stack.count > 1 ? "x" + stack.count : "";
        string words = stack.prototype.name.upper + (trade::is_open && stack.count > 1 ? " x" + stack.count : "") + (holder == player ? worn_mark(index).upper : "") + wear_mark(stack) + (stack.stolen ? "  (STOLEN)" : "");
        if (list_row(x + u * 3, y, width - u * 6, words, value, live && index == chosen, trade::is_open && objection_at(index, holder == player) != "" ? pink_text_dim : pink_pale))
        {
            clicked = index;
        }
        y += row_height();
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

string details()
{
    if (chosen >= shown_holder().items.size || is_hidden(chosen))
    {
        return "";
    }
    content::prototype kind = shown_holder().items[chosen].prototype;
    return kind.name.upper + "   VALUE " + kind.item.value + "   WEIGHT " + text::fixed(kind.item.weight, 1) + "   " + (kind.weapon.exists ? "WEAPON" : kind.garment.exists ? "CLOTHING" : kind.remedy.exists ? "MEDICAL" : "GOODS");
}

string mending_help()
{
    if (!own_side || chosen >= player.items.size || player.items[chosen].wear < 0.005)
    {
        return "";
    }
    if (trade::is_open)
    {
        return trade::partner.trade.mends ? "   " + keys_of("base:menu_action_five") + " REPAIR FOR " + trade::mending_cost(chosen) : "";
    }
    return inventory::mended_with(chosen).exists ? "   " + keys_of("base:menu_action_five") + " REPAIR" : "";
}

string help()
{
    return keys_of("base:menu_select") + (trade::is_open ? (own_side ? " SELL" : " BUY") : own_side ? " PUT" : inventory::other.is_private ? " STEAL" : " TAKE")
         + "   " + keys_of("base:menu_action_three") + " STACK"
         + (trade::is_open ? "" : "   " + keys_of("base:menu_action_four") + (inventory::other.is_private ? " STEAL ALL" : " TAKE ALL"))
         + mending_help()
         + "   " + keys_of("base:menu_left", "base:menu_right") + " SIDE   " + keys_of("base:menu_back") + " LEAVE";
}

void draw_window()
{
    float  u       = unit();
    float  width   = math::minimum(ui::width * 0.86, ui::height * 1.5);
    float  height  = ui::height * 0.64;
    float  x       = (ui::width - width) * 0.5;
    float  y       = (ui::height - height) * 0.5;
    float  inner   = u * 9.6;
    float  column  = (width - inner * 3) * 0.5;
    bool   owned   = !trade::is_open && inventory::other.is_private;
    string refusal = trade::is_open && !is_hidden(chosen) ? objection_at(chosen, own_side) : "";
    veil(0.45);
    flat_panel(x, y, width, height, 0x08050de6, pink, 2);
    ui::font = "cyberfall:font_big";
    glowing(x + inner, y + u * 5, fitted(title(), width * 0.65), owned ? pink : pink_pale);
    ui::font = "cyberfall:font_mid";
    if (owned)
    {
        text_right(x + width - inner, y + u * 8, player::is_watched ? "SOMEBODY IS WATCHING" : "NOT YOURS", player::is_watched ? pink : pink_text_dim);
    }
    draw_column(inventory::other, !own_side, x + inner,              y + u * 26, column, height - u * 62);
    draw_column(player,           own_side,  x + inner * 2 + column, y + u * 26, column, height - u * 62);
    ui::font = "cyberfall:font_page";
    ui::text(x + inner, y + height - u * 30, refusal != "" ? refusal.upper : details(), refusal != "" ? pink : cactus);
    ui::help(x + inner, y + height - u * 15, help(), pink_text_dim, cactus);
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
    chosen = math::maximum(math::minimum(chosen, int64(shown_holder().items.size) - 1), 0);
    if (is_hidden(chosen))
    {
        step_chosen(0);
    }
    turn_wheel();
    draw_window();
}
