// shipwrecks lost chest tag-based script (drop)
// item -> usable mode
#include "x2_inc_switches"
#include "x0_i0_position"
#include "_mod_include"

void handleDropped(object chestI, location loc);
location pickLocation(object pc, object dropped);

void main()
{
    object chestI;
    object pc;
    object dropped;
    switch( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_UNACQUIRE:
            chestI = GetModuleItemLost();
            pc = GetModuleItemLostBy();
            dropped = GetNearestObjectByTag("pir_lostchest", pc);
            if (chestI == dropped)
            {
                PrintString("[pir_lostchest] " + GetName(pc) + ", " + GetName(chestI));
                handleDropped(chestI, pickLocation(pc, dropped));
            }
            else
                PrintString("[pir_lostchest] chest was given away by " + GetName(pc));
            break;

        case X2_ITEM_EVENT_ACQUIRE:
            chestI = GetModuleItemAcquired();
            pc = GetModuleItemAcquiredBy();
            PrintString("[pir_lostchest] chest was picked up by " + GetName(pc));
            break;
    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}

void handleDropped(object chestI, location loc)
{
    // item -> usable
    object chestP = CreateObject(OBJECT_TYPE_PLACEABLE, "pir_lostchestp", loc);
    PrintString("[pir_lostchest] created placeable: " + GetName(chestP));

    SetName(chestP, GetName(chestI));
    // opened state
    int opened = GetLocalInt(chestI, "Opened");
    if (opened)
    {
        SetLocalInt(chestP, "Opened", opened);
        SetLocalString(chestP, "OpenedBy", GetLocalString(chestI, "OpenedBy"));
        // standard content state
        SetLocalInt(chestP, "MoonAmulet", GetLocalInt(chestI, "MoonAmulet"));
        SetLocalInt(chestP, "MoonBow", GetLocalInt(chestI, "MoonBow"));
    }
    PrintString("[pir_lostchest] destroy item: " + GetName(chestI));
    ForceDestroyObject(chestI, 0.0f);
}

location pickLocation(object pc, object dropped)
{
    // location of dropped item but facing from PC
    // note: slightly wonky if they drop via radial menu, but
    //       works OK with targeted drop
    location loc = GetLocation(dropped);
    float face = GetFacing(pc);
    return Location(
        GetAreaFromLocation(loc),
        GetPositionFromLocation(loc),
        face);
}
