// tag-based script for BootsofTraveling
#include "x2_inc_switches"
#include "wog_speed_inc"

void main()
{
    object oPC;
    switch ( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_EQUIP:
            //PrintString("[bootsoftraveling] equipped");
            oPC = GetPCItemLastEquippedBy();
            ApplyBootEffect(oPC , TRUE );
            break;
        case X2_ITEM_EVENT_UNEQUIP:
            //PrintString("[bootsoftraveling] unequipped");
            oPC = GetPCItemLastUnequippedBy();
            RemoveBootEffect(oPC, TRUE );
            break;
    }
    //DelayCommand(3.0f, listEffects(oPC, "bootsoftraveling"));
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}

