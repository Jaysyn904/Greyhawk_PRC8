// action 1: open the chest and look inside
// usable -> inventory mode
#include "_mod_include"
void main()
{
    object pc = GetPCSpeaker();
    if (GetIsPC(OBJECT_SELF))
        pc = OBJECT_SELF; // called from pir_sw_a7

    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    DeleteLocalObject(pc, "PIR_LOSTCHEST");
    PrintString("[pir_lostchest_a1] " + GetName(pc) + ", " + GetName(chest));
    if ( GetIsObjectValid(chest) )
    {
        object invChest = CreateObject(OBJECT_TYPE_PLACEABLE, "pir_invchest", GetLocation(chest));
        if ( !GetIsObjectValid(invChest) )
        {
            SendMessageToPC(pc, "BUG (a1): failed to create openable chest - please report");
            return;
        }
        PrintString("[pir_lostchest_a1] created placeable: " + GetName(invChest));
        SetName(invChest, GetName(chest));
        // opened state
        SetLocalInt(invChest, "Opened", TRUE);
        SetLocalString(invChest, "OpenedBy", GetName(pc));

        if ( GetLocalInt(chest, "Opened") ) // has been previously opened
        {
            // invChest is created with two items: remove if they were taken
            int moonAmulet = GetLocalInt(chest, "MoonAmulet");
            int moonBow = GetLocalInt(chest, "MoonBow");
            object item = GetFirstItemInInventory(invChest);
            while ( GetIsObjectValid(item) )
            {
                if ( GetTag(item) == "pir_am_moon" && !moonAmulet )
                {
                    PrintString("[pir_lostchest_a1] destroy item: Moon Amulet");
                    ForceDestroyObject(item, 0.0f);
                }
                else if ( GetTag(item) == "pir_moonbow" && !moonBow )
                {
                    PrintString("[pir_lostchest_a1] destroy item: Moon Bow");
                    ForceDestroyObject(item, 0.0f);
                }
                item = GetNextItemInInventory(invChest);
            }
        }

        // copy this var (see pir_sw_a7, from finale of SW quest convo)
        PrintString("[pir_lostchest_a1] destroy placeable:" + GetName(chest));
        ForceDestroyObject(chest, 0.0f);

        AssignCommand(pc, ClearAllActions());
        AssignCommand(pc, ActionInteractObject(invChest));
        //FloatingTextStringOnCreature("Click again  to access chest content", pc, FALSE);
    }
    else
        SendMessageToPC(pc, "BUG (a1): failed to find chest placeable - please report");
}
