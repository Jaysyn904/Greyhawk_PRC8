// tag-based script to track equip events for PC Skin
#include "x2_inc_switches"
#include "wog_horse_inc"

void main()
{
    object oPC = GetPCItemLastEquippedBy();
    switch ( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_EQUIP:
            DebugMessage("[x3_it_pchide] EQUIPPED: " + GetName(oPC));
            break;
        case X2_ITEM_EVENT_UNEQUIP:
            DebugMessage("[x3_it_pchide] UNEQUIPPED: " + GetName(oPC));
            break;
    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}
