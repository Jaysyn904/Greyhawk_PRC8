//:://////////////////////////////////////////////////
//:: tk_rust_percept
/*
  OnPerception event handler for rust monsters.

  Handles behavior when perceiving a creature for the
  first time. For the most part, this means ignoring
  the creature, but if we're not eating and the
  perceived creature has metal...

  NOTE: This event serves as a backup for the heartbeat
  event to make sure the rust monster goes after nearby
  metal. Otherwise we ignore visual and audial perceptions
  because rust monsters hunt with scent.

  This also implements tracking creatures "by scent".
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////


#include "tk_rust_inc"


void main()
{
    object oSelf = OBJECT_SELF;

    // If runnning very low AI (a.k.a. no PCs in the area) then abort (for performance).
    if ( GetAILevel(oSelf) == AI_LEVEL_VERY_LOW )
        return;

    if ( GetLastPerceptionSeen()  ||  GetLastPerceptionHeard() )
    {
        // Perceived someone new. Make sure the heartbeat is not too slow to react.
        // But avoid interrupting more important stuff like combat and conversation.
        if ( !IsInConversation(oSelf)  &&  !GetIsInCombat(oSelf) )
            HuntMetal();
    }

    else
    {
        // Someone disappeared. This only matters if it's someone we're fighting.
        object oPerceived = GetLastPerceived();
        if ( oPerceived == GetAttackTarget(oSelf)  ||  oPerceived == GetAttemptedAttackTarget() )
        {
            // Metal matters.
            if ( GetWornMetalItem(oPerceived) != OBJECT_INVALID  ||
                 GetPossessedMetalItem(oPerceived) != OBJECT_INVALID )
            {
                // Rusties are relentless.
                SetLocalObject(oSelf, LV_RUST_TRACKING, oPerceived);
                HuntMetal();
            }
            else
            {
                float fDistance = GetDistanceToObject(oPerceived);

                // If they are close and we feel threatened, attack them based on scent.
                if ( 0.0 <= fDistance  &&  fDistance <= RUST_THREAT_DETECT_RANGE  &&
                     IsRustMonsterThreatened(oSelf) )
                    ActionAttack(oPerceived);
                else
                {
                    // Forget about it.
                    ClearAllActions(TRUE);
                    HuntMetal(TRUE);
                }
            }
        }
    }

    // Send the user-defined event signal for "seen" events, if it was requested.
    // (Standard behavior.)
    if ( GetLastPerceptionSeen()  &&  GetSpawnInCondition(NW_FLAG_PERCIEVE_EVENT) )
        SignalEvent(oSelf, EventUserDefined(EVENT_PERCEIVE));
}

