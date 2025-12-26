// action 4: pick up the chest
// usable -> item mode
#include "_mod_include"
void main()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    DeleteLocalObject(pc, "PIR_LOSTCHEST");
    PrintString("[pir_lostchest_a4] " + GetName(pc) + ", " + GetName(chest));
    if ( GetIsObjectValid(chest) )
    {
        // placeable -> item on PC
        object chestItem = CreateItemOnObject("pir_lostchest", pc);
        PrintString("[pir_lostchest_a4] created item: " + GetName(chestItem));

        SetName(chestItem, GetName(chest));

        // opened state
        int opened = GetLocalInt(chest, "Opened");
        if (opened)
        {
            SetLocalInt(chestItem, "Opened", opened);
            SetLocalString(chestItem, "OpenedBy", GetLocalString(chest, "OpenedBy"));
            // standard content state
            SetLocalInt(chestItem, "MoonAmulet", GetLocalInt(chest, "MoonAmulet"));
            SetLocalInt(chestItem, "MoonBow", GetLocalInt(chest, "MoonBow"));
        }
        PrintString("[pir_lostchest_a4] destroy placeable: " + GetName(chest));
        ForceDestroyObject(chest, 0.0f);
    }
    else
        SendMessageToPC(pc, "BUG (a4): failed to find chest placeable - please report");
}


