#include "../shared/oasis.as"

uint  chosen   = 0;
uint  top_row  = 0;
int64 amount   = 1;
bool  own_side = false;
bool  was_open = false;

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
    amount = 1;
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

int64 MostNow()
{
    int64 count = chosen < ShownHolder().items.size ? ShownHolder().items[chosen].count : 1;
    return Math::Maximum(Trade::is_open && PriceAt(chosen, own_side) > 0 ? Math::Minimum(count, Trade::Coins(own_side ? Trade::partner : player) / PriceAt(chosen, own_side)) : count, int64(1));
}

void ChangeAmount(int64 step)
{
    amount = amount + step > MostNow() ? 1 : amount + step < 1 ? MostNow() : amount + step;
    Sound::Play("sound:tick");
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
    return Fuel::Share(stack.thing) >= 0 ? "  " + Fuel::Shown(Fuel::Amount(stack.thing)) : stack.wear < 0.005 ? "" : "  " + Math::Floor((1 - stack.wear) * 100 + 0.5) + "%";
}

void TurnTo(bool own)
{
    own_side = own;
    chosen   = 0;
    top_row  = 0;
    StepChosen(0);
    Sound::Play("sound:tick");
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
        TurnTo(action == "base:menu_left");
    }
    else if (action == "base:menu_select")
    {
        MoveChosen(amount);
        amount = 1;
    }
    else if (action == "base:menu_action" || action == "base:menu_action_secondary")
    {
        ChangeAmount(action == "base:menu_action" ? 1 : -1);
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

bool IsBarred(uint index, bool own)
{
    return Trade::is_open && ObjectionAt(index, own) != "";
}

string NameOf(Object holder, uint index)
{
    ItemStack stack = holder.items[index];
    return stack.prototype.name + (holder == player && Inventory::IsWorn(index) ? "  (worn)" : "") + WearMark(stack) + (stack.stolen ? "  (stolen)" : "");
}

string Verb(bool own)
{
    return Trade::is_open ? (own ? "SELL" : "BUY") : own ? "PUT" : Inventory::other.is_private ? "STEAL" : "TAKE";
}

float MachineHead(float x, float y, float width, string words)
{
    float u = Unit();
    Ui::font = "cyberfall:lcd_words";
    Ui::Cut(x, y, width, Ui::line_height + u * 4, u, 0x86a05cff);
    Ui::Text(x + u * 4 + 1, y + u * 2 + 1, Fitted(words.upper, width - u * 8), 0x14200f40);
    Ui::Text(x + u * 4, y + u * 2, Fitted(words.upper, width - u * 8), 0x14200fff);
    return y + Ui::line_height + u * 9;
}

void DrawSide(Object holder, float x, float y, float width, float height)
{
    float u       = Unit();
    bool  own     = holder == player;
    bool  live    = own == own_side;
    uint  size    = holder.items.size;
    uint  shown   = 0;
    int   clicked = -1;
    string coins  = Trade::is_open ? Trade::Coins(holder) + " " + Trade::money.name.upper : "";
    Box(x, y, width, height, live ? copper : copper_muted);
    float  inner  = width - u * 16;
    x += u * 8;
    Ui::font = "cyberfall:font_page";
    TextRight(x + inner, y + u * 6, coins, live ? lime : faint);
    float row  = Trade::is_open && !own && !holder.temper.exists ? MachineHead(x, y + u * 5, inner - Ui::TextWidth(coins) - u * 6, holder.name) : Head(x, y + u * 5, inner - Ui::TextWidth(coins) - u * 6, own ? "Your things" : holder.name, live ? rose : faint);
    Ui::Rectangle(x, row - u * 4, inner, Hair(), Ui::Faded(rose, 0.4));
    row = ListHead(x, row, inner, "ITEM", "QTY", Trade::is_open ? "PRICE" : "WT");
    uint fits  = LinesIn(y + height - row - u * 4);
    uint first = live ? FirstRow(top_row, chosen, size, fits) : 0;
    top_row = live ? first : top_row;
    Slide(x + inner + u * 5, row, fits * LineTall(), first, fits, size);
    for (uint index = first; index < size && shown < fits; index++)
    {
        ItemStack stack = holder.items[index];
        if (Trade::is_open && stack.prototype == Trade::money)
        {
            continue;
        }
        if (Line(x, row, inner, IconOf(stack.prototype), NameOf(holder, index), "" + stack.count, Trade::is_open ? "" + PriceAt(index, own) : Text::Fixed(stack.prototype.item.weight * stack.count, 1), live && index == chosen, IsBarred(index, own) ? switched_off : stack.stolen ? danger : cream, IsBarred(index, own) ? switched_off : lime))
        {
            clicked = index;
        }
        row += LineTall();
        shown++;
    }
    if (shown == 0)
    {
        Ui::Text(x, row + u * 2, "Nothing", faint);
    }
    if (clicked >= 0)
    {
        top_row  = first;
        own_side = own;
        chosen   = clicked;
        amount   = 1;
        Sound::Play("sound:tick");
    }
}

void DrawPreview(float x, float y, float width, float height)
{
    float u = Unit();
    Box(x, y, width, height);
    if (chosen >= ShownHolder().items.size || IsHidden(chosen))
    {
        return;
    }
    ItemStack          stack = ShownHolder().items[chosen];
    Content::Prototype kind  = stack.prototype;
    float              row   = Head(x + u * 8, y + u * 5, width - u * 16, kind.name, lime);
    ItemPicture(kind, x + u * 10, row + u * 2, width - u * 20, height * 0.36);
    row = Words(x + u * 8, row + height * 0.36 + u * 6, width - u * 16, AboutOf(kind)) + u * 4;
    Ui::Rectangle(x + u * 8, row, width - u * 16, 1, Ui::Faded(copper, 0.4));
    row = Pair(x + u * 8, row + u * 4, width - u * 16, "Kind", KindOf(kind));
    row = Pair(x + u * 8, row, width - u * 16, "Value", "" + kind.item.value);
    row = Pair(x + u * 8, row, width - u * 16, "Weight", Text::Fixed(kind.item.weight, 1) + " kg");
    if (kind.weapon.exists)
    {
        row = Pair(x + u * 8, row, width - u * 16, "Damage", Math::Round(kind.weapon.damage) + (kind.weapon.handling.pellets > 1 ? " x " + kind.weapon.handling.pellets : ""));
        row = Pair(x + u * 8, row, width - u * 16, "Condition", Math::Round((1 - stack.wear) * 100) + "%");
    }
    if (stack.stolen)
    {
        Pair(x + u * 8, row, width - u * 16, "Stolen from", stack.owner.exists ? stack.owner.name : "Somebody", danger);
    }
}

void DrawDeal(float x, float y, float width, float height)
{
    float  u        = Unit();
    bool   possible = chosen < ShownHolder().items.size && !IsHidden(chosen);
    string refusal  = possible && Trade::is_open ? ObjectionAt(chosen, own_side) : "";
    float  words    = y + (height - LineTall()) * 0.5 + LineTall() * 0.19;
    float  tall     = height * 0.6;
    float  wide     = width * 0.27;
    amount = Math::Minimum(amount, MostNow());
    Box(x, y, width, height);
    Ui::font = "cyberfall:font_mid";
    float  arrow = x + u * 10 + Ui::TextWidth("QUANTITY:") + u * 8;
    Ui::Text(x + u * 10, words, "QUANTITY:", rose);
    if (Input::IsClicked(arrow - u * 4, y, u * 12, height) || Input::IsClicked(arrow + u * 34, y, u * 12, height))
    {
        ChangeAmount(Input::pointer_x < arrow + u * 20 ? -1 : 1);
    }
    for (int side = -1; side <= 1; side += 2)
    {
        float tip = arrow + u * (side < 0 ? 1 : 41);
        Ui::Line(tip - side * u * 3, y + height * 0.5 - u * 4, tip, y + height * 0.5, Hair() * 1.6, copper);
        Ui::Line(tip, y + height * 0.5, tip - side * u * 3, y + height * 0.5 + u * 4, Hair() * 1.6, copper);
    }
    Ui::Outline(arrow + u * 8, y + (height - tall) * 0.5, u * 26, tall, u * 2, Hair(), copper);
    Ui::Text(arrow + u * 21 - Ui::TextWidth("" + amount) * 0.5, words, "" + amount, lime);
    string total = refusal != "" ? refusal : !possible ? "" : Trade::is_open ? "TOTAL (" + Verb(own_side) + "):  " + PriceAt(chosen, own_side) * amount + " " + Trade::money.name.upper : "WEIGHT:  " + Text::Fixed(ShownHolder().items[chosen].prototype.item.weight * amount, 1) + " KG";
    Ui::Text(arrow + u * 54, words, Fitted(total.upper, x + width - wide - u * 16 - arrow - u * 54), refusal != "" ? danger : lime);
    if (Button(x + width - wide - u * 8, y + (height - tall) * 0.5, wide, tall, KeysOf("base:menu_select") + " " + Verb(own_side) + " " + amount, true, possible && refusal == ""))
    {
        Input::Press("base:menu_select");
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
    return KeysOf("base:menu_left", "base:menu_right") + " SIDE   " + KeysOf("base:menu_action_secondary", "base:menu_action") + " QTY   " + KeysOf("base:menu_action_three") + " STACK"
         + (Trade::is_open ? "" : "   " + KeysOf("base:menu_action_four") + (Inventory::other.is_private ? " STEAL ALL" : " TAKE ALL"))
         + MendingHelp()
         + "   " + KeysOf("base:menu_back") + " BACK";
}

void DrawWindow()
{
    float u    = Unit();
    float x    = PageLeft();
    float gap  = u * 4;
    float deal = Ui::height * 0.08;
    float tall = PageTall() - deal - gap;
    float side = (PageWide() - gap * 2) * 0.36;
    bool  own  = own_side;
    Shell(Trade::is_open ? Trade::partner.name : Inventory::other.name, Trade::is_open ? "Trader" : Player::is_watched ? "Somebody is watching" : Inventory::other.is_private ? "Not yours" : "Container", Inventory::other.is_private && !Trade::is_open ? danger : amber);
    TabStrip(x, MainTop() + u * 4, TabWide(Verb(true)) + TabWide(Verb(false)), TabTall());
    if (Tab(x, MainTop() + u * 4, TabTall(), Verb(true), own))
    {
        TurnTo(true);
    }
    if (Tab(x + TabWide(Verb(true)), MainTop() + u * 4, TabTall(), Verb(false), !own))
    {
        TurnTo(false);
    }
    PageNote(MoneyShown());
    DrawSide(player,           x,                           PageTop(), side, tall);
    DrawSide(Inventory::other, x + PageWide() - side,       PageTop(), side, tall);
    DrawPreview(x + side + gap, PageTop(), PageWide() - side * 2 - gap * 2, tall);
    DrawDeal(x, PageTop() + tall + gap, PageWide(), deal);
    ShellFoot("", Help());
}

void OnUpdate(float seconds)
{
    clock += seconds;
    if (Inventory::is_open && !was_open)
    {
        own_side = false;
        chosen   = 0;
        top_row  = 0;
        amount   = 1;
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
