#include "../shared/oasis.as"

const float quiet_for = 0.4;

uint  chosen   = 0;
bool  was_open = false;
float open_for = 0;

uint PartCount()
{
    uint count = 0;
    for (uint index = 0; index < player.items.size; index++)
    {
        count += IsLoose(index) ? 1 : 0;
    }
    return count;
}

bool IsLoose(uint index)
{
    return Implant::IsPart(index) && !Implant::IsFitted(index);
}

uint StackOf(uint row)
{
    for (uint index = 0; index < player.items.size; index++)
    {
        if (IsLoose(index))
        {
            if (row == 0)
            {
                return index;
            }
            row--;
        }
    }
    return player.items.size;
}

uint RowCount()
{
    return Implant::slots + PartCount();
}

string StateOf(uint slot)
{
    Object part = Implant::Fitted(slot);
    return !part.exists                 ? ""
         : part.implant.wear >= 1       ? "given out"
         : Implant::Glitch(slot) > 0    ? "failing"
         : !Implant::IsWorking(slot)    ? "no power"
         : part.implant.wear > 0        ? Math::Round(part.implant.wear * 100) + "% worn"
         :                                "works";
}

void Choose()
{
    if (chosen < Implant::slots)
    {
        Implant::TakeOut(chosen);
    }
    else
    {
        Implant::Fit(StackOf(chosen - Implant::slots));
    }
}

void OnActionPressed(Content::Action action)
{
    if (!Implant::is_open || open_for < quiet_for)
    {
        return;
    }
    if (action == "base:menu_up" || action == "base:menu_down")
    {
        chosen = (chosen + (action == "base:menu_down" ? 1 : RowCount() - 1)) % RowCount();
        Sound::Play("sound:tick");
    }
    else if (action == "base:menu_select")
    {
        Choose();
    }
    else if (action == "base:menu_action_five" && chosen < Implant::slots)
    {
        Implant::Mend(chosen);
    }
}

string PowerShown()
{
    return "POWER " + Text::Fixed(Implant::power_used, 0) + " / " + Text::Fixed(Implant::power, 0);
}

Content::Prototype KindAt(uint row)
{
    return row < Implant::slots ? Implant::Fitted(row).prototype : player.items[StackOf(row - Implant::slots)].prototype;
}

bool DrawRow(float x, float y, float width, uint row)
{
    bool   is_slot = row < Implant::slots;
    bool   live    = row == chosen;
    string name    = KindAt(row).exists ? KindAt(row).name : "-";
    string value   = is_slot ? StateOf(row).upper : "" + KindAt(row).implant.power;
    if (Input::IsOver(x, y, width, LineTall()))
    {
        chosen = row;
    }
    Ui::font = "cyberfall:font_mid";
    bool clicked = Line(x, y, width, "cyberware", is_slot ? Implant::SlotName(row) : name, "", value, live, is_slot ? rose : cream, is_slot && !Implant::IsWorking(row) ? danger : lime);
    if (is_slot)
    {
        Ui::Text(x + width * 0.2, y + (LineTall() - Ui::line_height) * 0.5, Fitted(name, width * 0.6), !KindAt(row).exists ? switched_off : live ? 0xffffffff : cream);
    }
    return clicked;
}

void DrawChosen(float x, float y, float width, float height)
{
    float              u       = Unit();
    bool               is_slot = chosen < Implant::slots;
    Content::Prototype kind    = KindAt(chosen);
    string             problem = is_slot ? Implant::WhyNotTakeOut(chosen) : Implant::WhyNotFit(StackOf(chosen - Implant::slots));
    float              row     = Head(x, y, width, kind.exists ? kind.name : Implant::SlotName(chosen), lime);
    if (!kind.exists)
    {
        Words(x, row + u * 3, width, "Nothing is built in here.", faint);
        return;
    }
    Icon("cyberware", x + width * 0.36, row + u * 2, width * 0.28, copper);
    row = Words(x, row + width * 0.28 + u * 6, width, kind.implant.about) + u * 5;
    row = Pair(x, row, width, "Place", Implant::SlotName(is_slot ? chosen : SlotNamed(kind.implant.slot)));
    row = Pair(x, row, width, "Draws", "" + kind.implant.power);
    row = Pair(x, row, width, "When hit or wet", kind.implant.shock > 0.2 ? "Fails often" : kind.implant.shock > 0 ? "Fails at times" : "Holds", kind.implant.shock > 0.2 ? danger : lime);
    if (is_slot)
    {
        row = Pair(x, row, width, "Condition", Math::Round((1 - Implant::Fitted(chosen).implant.wear) * 100) + "%", Implant::Fitted(chosen).implant.wear > 0.5 ? danger : lime);
    }
    Words(x, y + height - u * 60, width, problem, danger);
    Ui::font = "cyberfall:font_mid";
    if (Button(x, y + height - u * 22, width, u * 18, KeysOf("base:menu_select") + (is_slot ? " TAKE OUT  " : " BUILD IN  ") + Implant::fee, true, problem == ""))
    {
        Choose();
    }
    else if (is_slot && Implant::MendingCost(chosen) > 0 && Button(x, y + height - u * 44, width, u * 18, KeysOf("base:menu_action_five") + " REPAIR  " + Implant::MendingCost(chosen), false, true, amber))
    {
        Implant::Mend(chosen);
    }
}

uint SlotNamed(string name)
{
    for (uint slot = 0; slot < Implant::slots; slot++)
    {
        if (Implant::SlotName(slot).lower == name)
        {
            return slot;
        }
    }
    return 0;
}

void DrawSurgery()
{
    float u      = Unit();
    float width  = Math::Minimum(Ui::width * 0.86, Ui::height * 1.4);
    float height = Ui::height * 0.8;
    float x      = (Ui::width - width) * 0.5;
    float y      = Ui::height * 0.07;
    float inner  = u * 13;
    float list   = width * 0.58;
    Popup(x, y, width, height);
    Ui::font = "cyberfall:font_label";
    Ui::Text(x + inner, y + inner, Implant::surgeon.name.upper, rose);
    Ui::font = "cyberfall:font_terminal";
    TextRight(x + width - inner, y + inner, PowerShown() + "     " + MoneyShown(), lime);
    float row = y + inner + u * 22;
    float top = row;
    row  = ListHead(x + inner, row, list - inner, "BUILT IN", "", "STATE") + u * 2;
    for (uint slot = 0; slot < Implant::slots; slot++)
    {
        if (DrawRow(x + inner, row, list - inner, slot))
        {
            chosen = slot;
        }
        row += LineTall();
    }
    row  = ListHead(x + inner, row + u * 8, list - inner, "IN YOUR POCKETS", "", "DRAWS") + u * 2;
    uint fits  = LinesIn(y + height - inner - row);
    uint first = chosen < Implant::slots + fits ? 0 : chosen + 1 - Implant::slots - fits;
    for (uint part = first; part < PartCount() && part < first + fits; part++)
    {
        if (DrawRow(x + inner, row, list - inner, Implant::slots + part))
        {
            chosen = Implant::slots + part;
        }
        row += LineTall();
    }
    if (PartCount() == 0)
    {
        Words(x + inner, row, list - inner, "No parts with you. The clinic sells some, the pawnbroker cheaper ones.", faint);
    }
    DrawChosen(x + list + inner, top, width - list - inner * 2, y + height - inner - top);
    ShellFoot("WHAT IS TAKEN OUT GOES BACK INTO YOUR POCKET", KeysOf("base:menu_up", "base:menu_down") + " CHOOSE   " + KeysOf("base:menu_select") + " DO IT   " + KeysOf("base:menu_back") + " LEAVE");
}

void DrawFailing()
{
    for (uint line = 0; line < 7; line++)
    {
        double place = player.Random("failing " + line + " " + Math::Floor(clock * 14));
        Ui::Rectangle(0, place * Ui::height, Ui::width, 1 + place * 5, line % 2 == 0 ? 0x7fd8ff30 : 0xff5a4828);
    }
}

void DrawRunning()
{
    float u    = Unit();
    float tall = u * 21;
    float y    = Ui::height * 0.76;
    for (uint slot = 0; slot < Implant::slots; slot++)
    {
        float runs  = Implant::Running(slot);
        float rests = Implant::Resting(slot);
        if (runs > 0 || rests > 0)
        {
            Chip(u * 10, y, u * 142, tall);
            Icon("cyberware", u * 14, y + u * 4, u * 13, runs > 0 ? lime : switched_off);
            Ui::font = "cyberfall:font_small";
            Ui::Text(u * 31, y + u * 4, Fitted(Implant::Fitted(slot).name.upper, u * 116), runs > 0 ? lime : faint);
            Bar(u * 31, y + u * 13, u * 114, u * 4.5, runs > 0 ? runs : 1 - rests, runs > 0 ? lime : copper_muted);
            y -= tall + u * 4;
        }
    }
}

void OnUpdate(float seconds)
{
    clock += seconds;
    if (Implant::is_open && !was_open)
    {
        chosen = PartCount() > 0 ? Implant::slots : 0;
    }
    was_open = Implant::is_open;
    open_for = was_open ? open_for + seconds : 0;
    if (Input::is_paused)
    {
        return;
    }
    if (was_open)
    {
        chosen = Math::Minimum(chosen, Math::Maximum(int64(RowCount()) - 1, 0));
        DrawSurgery();
        return;
    }
    for (uint slot = 0; slot < Implant::slots; slot++)
    {
        if (Implant::Glitch(slot) > 0)
        {
            DrawFailing();
            break;
        }
    }
    if (!Input::menu_open)
    {
        DrawRunning();
    }
}
