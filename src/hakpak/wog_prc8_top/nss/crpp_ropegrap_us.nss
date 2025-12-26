// OnUsed script for the rope bundle w/ grappling hook.
// Starts a conversation if climbing the rope is possible; otherwise it
// just retrieves the rope.

// This script should be kept identical to crpp_ropebnd_us. There are two
// scripts for historical reasons, but only one is really needed (if the
// placeable blueprints are updated).

#include "crp_inc_rope"

void main()
{
    object oUser = GetLastUsedBy();
    object oRopeTop = OBJECT_SELF;

    // See if there is a transition configured.
    if ( GetIsObjectValid(GetLocalObject(oRopeTop, ROPE_LV_LINK)) )
        // Let the user decide what to do next.
        ActionStartConversation(oUser, "crpco_rope", TRUE, FALSE);
    else
    {
        // Just collect the rope.
        AssignCommand(oUser, ActionMoveToObject(oRopeTop));
        AssignCommand(oUser, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 2.0));
        AssignCommand(oUser, ActionDoCommand(GatherRope(oRopeTop)));
    }
}
