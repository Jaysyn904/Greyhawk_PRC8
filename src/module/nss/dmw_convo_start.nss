// dmw_convo_start.nss
//
// Goes OnPerceived of a creature
/* Modified to be party-aware, AI-friendly, and non-interruptive.
   -- The Krit */

#include "nw_i0_plot"

void main()
{
    // We want to start a conversation with a perceived PC, but we
    // shouldn't interrupt an earlier conversation attempt or combat.
    if ( GetCurrentAction() != ACTION_DIALOGOBJECT  &&
         !IsInConversation(OBJECT_SELF)  &&  !GetIsInCombat() )
    {
        object oPerceived = GetLastPerceived();
        // We will only react to seeing PCs. (Not heard, not disappeared, not NPCs.)
        if ( GetIsPC(oPerceived)  &&  GetLastPerceptionSeen() )
            // Only start this conversation once per party.
            // The local integer named after our tag is a "do once" flag.
            if ( !GetPLocalInt(oPerceived, GetTag(OBJECT_SELF)) )
            {
                // Mark this party as having been talked to.
                SetPLocalInt(oPerceived, GetTag(OBJECT_SELF), TRUE);

                // Safety check -- make sure we are not hostile.
                if ( GetIsEnemy(oPerceived) )
                    SetIsTemporaryFriend(oPerceived);
                // Start the conversation.
                ClearAllActions();
                ActionStartConversation(oPerceived);
                // Done. Do not proceed to AI scripts.
                return;
            }
    }

    // This is not an event we care about. Pass it on to the standard script (for AI processing).
    ExecuteScript("nw_c2_default2", OBJECT_SELF);
}

