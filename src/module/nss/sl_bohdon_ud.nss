//::///////////////////////////////////////////////
//:: Bohdon: On User Defined
//:: SL_Bohdon_UD
//:://////////////////////////////////////////////
/*
    Determines the course of action to be taken
    on a user defined event.
*/
//:://////////////////////////////////////////////


// The critical distance at which we will drop combat to follow our rescuer.
const float TOO_FAR_BEHIND = 50.0;

void main()
{
    // OnHeartbeat event hook:
    if ( GetUserDefinedEventNumber() == EVENT_HEARTBEAT )
    {
        // See if there is someone we should be following.
        object oFollow = GetLocalObject(OBJECT_SELF, "FOLLOWING");
        // Use GetIsObjectValid here because a logged off PC is not valid, but
        // is not OBJECT_INVALID.
        if ( GetIsObjectValid(oFollow) )
        {
            float fDistance = GetDistanceToObject(oFollow);
            // For simplicity, translate an error distance to something big.
            if ( fDistance < 0.0 )
                fDistance = TOO_FAR_BEHIND;

            if ( GetIsInCombat()  &&  fDistance < TOO_FAR_BEHIND )
            {
                // If something should be done in combat (e.g. saying something
                // like "Some rescue this is."), put it here.

                // We are fighting our way out. Don't interrupt it.
                return;
            }
            // Don't interrupt a conversation. It looks bad.
            else if ( !IsInConversation(OBJECT_SELF) )
            {
                // Follow our rescuer.
                ClearAllActions();
                // A forced move should prevent teleporting.
                ActionForceMoveToObject(oFollow, TRUE, 1.0, 8.0);
                // Once we catch up, a forced follow should handle area transitions.
                ActionForceFollowObject(oFollow, 1.0);
            }
        }// End of having a valid object to follow.
    }// End of heartbeat event hook.
}

