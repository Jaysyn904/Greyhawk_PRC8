//::///////////////////////////////////////////////
//:: tk_detector_ent
//:://////////////////////////////////////////////
/*
    The OnEnter handler for a detector -- an area
    of effect that will respond to approaching creatures.
*/
//:://////////////////////////////////////////////
//:: Created by: The Krit
//:: Created on: October 24, 2007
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
        // Locate the associated object, and turn over processing to it.
        object oExecuter = GetLocalObject(oSelf, TK_DETECTOR_EXECUTER);
        SetLocalObject(oExecuter, TK_DETECTOR_INTRUDER, oIntruder);
        ExecuteScript(GetLocalString(oSelf, TK_DETECTOR_SCRIPT), oExecuter);

        if ( GetLocalInt(oSelf, TK_DETECTOR_ONESHOT) )
        {
            // Prevent a second firing.
            SetLocalInt(oSelf, "DID_ONENTER_ONCE", TRUE);
            DestroyObject(oSelf);
        }
    }
}

