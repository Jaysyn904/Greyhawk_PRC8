// HCR v3.2.0 - Removed include and "send for help" function to fix lag bug on spell cast.
//::////////////////////////////////////////////////////////////////////////////
//:: FileName:  NW_G0_Fear
//::////////////////////////////////////////////////////////////////////////////
/*
   This is the heartbeat that runs on a creature when the creature is under the
   fear effect.
*/
//::////////////////////////////////////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On:  , 2001
//::////////////////////////////////////////////////////////////////////////////
//:: Modified By: The Krit, to allow specifying an object to flee from initially.
//:: (and some cleanup).
//:: To take advantage of this, set a local object named "FEAR_SOURCE" on the
//:: frightened creature. The creature will flee from that object for 2 rounds
//:: before defaulting to the standard "flee from nearest hostile".
//::////////////////////////////////////////////////////////////////////////////

//#include "x0_inc_henai"

void main()
{
    object oSelf = OBJECT_SELF;

    //SendForHelp();

    //Allow the target to recieve commands for the round
    SetCommandable(TRUE, oSelf);
    ClearAllActions();

    // Find an object to flee from.
    object oFlee = GetLocalObject(oSelf, "FEAR_SOURCE");
    DeleteLocalObject(oSelf, "FEAR_SOURCE");    // Only valid for the first round.
    if ( GetIsObjectValid(oFlee) )
        // Remember this for next round.
        SetLocalObject(oSelf, "TK_FEAR_PrevSource", oFlee);
    else
    {
        // Check for what we fled from last round.
        oFlee = GetLocalObject(oSelf, "TK_FEAR_PrevSource");
        DeleteLocalObject(oSelf, "TK_FEAR_PrevSource"); // Only valid for the second round.

        // Check for no object found or possibly something left over from an earlier fright.
        if ( oFlee == OBJECT_INVALID  ||  GetArea(oFlee) != GetArea(oSelf)  ||
             GetDistanceBetween(oSelf, oFlee) > 40.0 ) // Not the 5.0 meters used later; this is special.
        {
            // Look for a nearby hostile creature.
            oFlee = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY,
                            oSelf, 1, CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN);
            // Reject oFlee if not nearby.
            if ( GetDistanceBetween(oSelf, oFlee) > 5.0 )
                oFlee = OBJECT_INVALID;
        }
    }

    // Flee!
    if ( oFlee != OBJECT_INVALID )
        ActionMoveAwayFromObject(oFlee, TRUE);

    // Disable the ability to recieve commands (until next round).
    SetCommandable(FALSE);
}

