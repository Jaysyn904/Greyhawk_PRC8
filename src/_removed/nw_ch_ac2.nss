//::///////////////////////////////////////////////
//:: Associate: On Percieve
//:: NW_CH_AC2
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Nov 19, 2001
//:://////////////////////////////////////////////
//:: Overhauled for WoG's AI -- The Krit, August 2012
//:://////////////////////////////////////////////

#include "hench_i0_ai"

void main()
{
    // Petrification blocks reactions.
    if ( GetHasEffect(EFFECT_TYPE_PETRIFY) )
        return;


    object oLastPerceived = GetLastPerceived();
    int bSeen = GetLastPerceptionSeen();


    // This is the equivalent of a force conversation bubble, should only be used
    // if you want an NPC to say something while he is already engaged in combat.
    if ( bSeen  &&  GetSpawnInCondition(NW_FLAG_SPECIAL_COMBAT_CONVERSATION) )
        SpeakOneLinerConversation();


    // Do not needlessly interupt combat.
    object oLastTarget = GetAttemptedAttackTarget();
    if ( !GetIsObjectValid(oLastTarget) )
        oLastTarget = GetAttackTarget();
    if ( !GetIsObjectValid(oLastTarget) )
        oLastTarget = GetAttemptedSpellTarget();
    if ( GetIsObjectValid(oLastTarget)  &&  oLastTarget != oLastPerceived )
    { } // Do nothing

    else if ( bSeen )
    {
        // Cannot see while sleeping.
        if ( GetHasEffect(EFFECT_TYPE_SLEEP) )
            return;

        if ( GetBehaviorState(NW_FLAG_BEHAVIOR_SPECIAL) )
            HenchDetermineSpecialBehavior();
        else if ( GetIsEnemy(oLastPerceived)  &&  !GetIsDead(oLastPerceived) )
        {
            if ( !GetAssociateState(NW_ASC_MODE_STAND_GROUND)  &&
                 !GetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH) )
            {
                SetFacingPoint(GetPosition(oLastPerceived));
                HenchDetermineCombatRound(oLastPerceived);
            }
        }
        // Linked up to the special conversation check to initiate a special
        // one-off conversation to get the PC's attention.
        else if ( GetSpawnInCondition(NW_FLAG_SPECIAL_CONVERSATION)  &&
                  GetIsPC(oLastPerceived)  &&  !GetIsDMPossessed(oLastPerceived) )
        {
            ActionStartConversation(OBJECT_SELF);
        }
    }

    // Maybe trigger search mode?
    else if ( GetLastPerceptionVanished()  || GetLastPerceptionInaudible() )
    {
        if ( !GetObjectSeen(oLastPerceived)  &&  !GetObjectHeard(oLastPerceived)  &&
             !GetIsDead(oLastPerceived)  &&  GetArea(oLastPerceived) == GetArea(OBJECT_SELF)  &&
             GetIsEnemy(oLastPerceived) )
        {
            SetEnemyLocation(oLastPerceived);
            // add check if target - prevents creature from following the target
            // due to ActionAttack without actually perceiving them
            if ( GetLocalObject(OBJECT_SELF, "LastTarget") == oLastPerceived )
            {
                DeleteLocalObject(OBJECT_SELF, "LastTarget");
                HenchDetermineCombatRound(oLastPerceived, TRUE);
            }
        }
    }

    if ( bSeen  &&  GetSpawnInCondition(NW_FLAG_PERCIEVE_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_PERCEIVE));
}

