// OnEnter script for the trigger marking the edge of the dinicthys' territroy
// in the GToI plane of water.


#include "nw_i0_generic"


void main()
{
    object oEnterer = GetEnteringObject();

    // The dinicthys attacks PCs who enter.
    if ( GetIsPC(oEnterer) )
    {
        object oFish = GetNearestObjectByTag("Dinicthys");
        AssignCommand(oFish, ActionMoveToObject(oEnterer, FALSE, 10.0));
        // Be nice to the stealthers?
        if ( GetObjectSeen(oEnterer, oFish) )
            // AI should handle the case of the PC being seen by the time oFish arrives.
            AssignCommand(oFish, ActionDoCommand(DetermineCombatRound(oEnterer)));
    }

    // The dinicthys does not leave its territory.
    else if ( GetTag(oEnterer) ==  "Dinicthys" )
    {
        AssignCommand(oEnterer, ClearAllActions());
        AssignCommand(oEnterer, ActionMoveToObject(GetNearestObjectByTag("WP_DinicthysRefusal", oEnterer)));

        // Feedback to the player (the first time).
        object oNearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, TRUE, oEnterer);
        if ( !GetLocalInt(oNearestPC, "DidFeedback_" + ObjectToString(OBJECT_SELF)) )
        {
            FloatingTextStringOnCreature("What a stroke of luck!  The Dinicthys is too large to enter the reefs!", oNearestPC);
            SetLocalInt(oNearestPC, "DidFeedback_" + ObjectToString(OBJECT_SELF), TRUE);
        }
    }
}

