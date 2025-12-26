//::///////////////////////////////////////////////
//:: tk_detector_ent2
//:://////////////////////////////////////////////
/*
    The OnEnter handler for a detector -- an area
    of effect that will respond to approaching creatures.
    This version sends a user-defined event instead
    of executing a script.
*/
//:://////////////////////////////////////////////
//:: Created by: The Krit
//:: Created in: August 2010
//:://////////////////////////////////////////////


#include "tk_detector_inc"


void main()
{
    object oSelf = OBJECT_SELF;

    // Only react if the one entering is a living (non-DM) enemy.
    object oIntruder = GetEnteringObject();
    if ( GetIsEnemy(oIntruder)  &&  !GetIsDead(oIntruder)  &&
         !GetIsDM(oIntruder)    &&  !GetLocalInt(oSelf, "DID_ONENTER_ONCE") )
    {
        // Fire the indicated event.
        object oSignaled = GetLocalObject(oSelf, TK_DETECTOR_EXECUTER);
        SetLocalObject(oSignaled, TK_DETECTOR_INTRUDER, oIntruder);
        SignalEvent(oSignaled,
                    EventUserDefined(GetLocalInt(oSelf, TK_DETECTOR_EVENTNUM)));

        if ( GetLocalInt(oSelf, TK_DETECTOR_ONESHOT) )
        {
            // Prevent a second firing.
            SetLocalInt(oSelf, "DID_ONENTER_ONCE", TRUE);
            DestroyObject(oSelf);
        }
    }
}

