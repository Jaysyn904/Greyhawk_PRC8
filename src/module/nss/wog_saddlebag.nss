// tag-based script for saddlebags to handle acquire/unacquire events

#include "x2_inc_switches"
#include "x3_inc_horse"
#include "wog_horse_inc"

void doAcquire(object item, object pc)
{
    DebugMessage("[wog_saddlebag] doAcquire: " + GetName(item) + "," + GetName(pc));
    SetSaddlebagEffect(pc);
}

void doUnacquire(object item, object pc)
{
    DebugMessage("[wog_saddlebag] doUnacquire: " + GetName(item) + "," + GetName(pc));
    removeSaddlebagIP(item);
}

void main()
{
    int ev = GetUserDefinedItemEventNumber();
    object item;
    object pc;
    object pc2;
    switch(ev)
    {
        case X2_ITEM_EVENT_ACQUIRE:
            item = GetModuleItemAcquired();
            pc = GetModuleItemAcquiredBy();
            doAcquire(item, pc);
            break;
        case X2_ITEM_EVENT_UNACQUIRE:
            item = GetModuleItemLost();
            pc = GetModuleItemLostBy();
            doUnacquire(item, pc);
            break;
        default:
            DebugMessage("[wog_saddlebag] unhandled event: " + IntToString(ev));
    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}


