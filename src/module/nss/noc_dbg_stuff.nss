// tag-based script for noc_dbg_stuff wand
#include "x2_inc_switches"

void main()
{
    switch ( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_ACTIVATE:
            object pc = GetItemActivator();
            object target = GetItemActivatedTarget();
            if (GetIsObjectValid(target))
            {
                SendMessageToPC(pc, "target name  : " + GetName(target));
                SendMessageToPC(pc, "target tag   : " + GetTag(target));
                SendMessageToPC(pc, "target resref: " + GetResRef(target));
            }
            else
                SendMessageToPC(pc, "You must target an object: item, placeable, creature, etc");
            break;

    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}

