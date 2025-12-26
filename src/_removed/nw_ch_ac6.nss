//::///////////////////////////////////////////////
//:: Associate: On Damaged
//:: NW_CH_AC6
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    If already fighting then ignore, else determine
    combat round
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Nov 19, 2001
//:: Modified By: Deva Winblood
//:: Modified On: Jan 17th, 2008
//:: Added Support for Mounted Combat Feat Support
//:://////////////////////////////////////////////
//:: Adapted for WoG's AI -- The Krit, August 2012
//:://////////////////////////////////////////////

#include "hench_i0_ai"
#include "x3_inc_horse"

// Determine whether to switch to new attacker
int SwitchTargets(object oCurTarget, object oNewEnemy);

void main()
{
    object oTarget = GetAttackTarget();
    object oDamager = GetLastDamager();
    object oMe = OBJECT_SELF;

    if ( !GetIsObjectValid(oDamager) )
        // Don't do anything; we don't have a valid damager.
        return;


    if ( !GetLocalInt(GetModule(),"X3_NO_MOUNTED_COMBAT_FEAT")  &&
         GetHasFeat(FEAT_MOUNTED_COMBAT)  &&  HorseGetIsMounted(oMe) )
    { // see if can negate some damage
        if ( GetLocalInt(oMe, "bX3_LAST_ATTACK_PHYSICAL") )
        { // last attack was physical
            int nHPBefore=GetLocalInt(oMe,"nX3_HP_BEFORE");
            if (!GetLocalInt(oMe, "bX3_ALREADY_MOUNTED_COMBAT"))
            { // haven't already had a chance to use this for the round
                SetLocalInt(oMe, "bX3_ALREADY_MOUNTED_COMBAT", TRUE);
                int nAttackRoll=GetBaseAttackBonus(oDamager)+d20();
                int nRideCheck=GetSkillRank(SKILL_RIDE,oMe)+d20();
                if (nRideCheck>=nAttackRoll&&!GetIsDead(oMe))
                { // averted attack
                    if (GetIsPC(oDamager)) SendMessageToPC(oDamager,GetName(oMe)+GetStringByStrRef(111991));
                    //if (GetIsPC(oMe)) SendMessageToPCByStrRef(oMe,111992);
                    if (GetCurrentHitPoints(oMe)<nHPBefore)
                    { // heal
                        effect eHeal=EffectHeal(nHPBefore-GetCurrentHitPoints(oMe));
                        AssignCommand(GetModule(),ApplyEffectToObject(DURATION_TYPE_INSTANT,eHeal,oMe));
                    } // heal
                } // averted attack
            } // haven't already had a chance to use this for the round
        } // last attack was physical
    } // see if can negate some damage


    // UNINTERRUPTIBLE ACTIONS
    if ( GetAssociateState(NW_ASC_IS_BUSY)            ||
         GetAssociateState(NW_ASC_MODE_STAND_GROUND)  ||
         GetCurrentAction() == ACTION_FOLLOW )
    {
        // We're busy, don't do anything
    }
    else
    {
        // DEFEND MASTER: Priority is to protect our master
        object oMasterEnemy = GetLastHostileActor(GetMaster());
        if ( GetAssociateState(NW_ASC_MODE_DEFEND_MASTER)  &&
             GetIsObjectValid(oMasterEnemy) )
        {
            oDamager = oMasterEnemy;
        }
        else if ( !SwitchTargets(oTarget, oDamager) )
            // Our current target is the more dangerous attacker.
            oDamager = oTarget;

        // Did we pick a new target?
        if ( oTarget != oDamager )
        {
            if ( GetBehaviorState(NW_FLAG_BEHAVIOR_SPECIAL) )
                HenchDetermineSpecialBehavior(oDamager);
            else
                HenchDetermineCombatRound(oDamager);
        }
    }

    // Signal the user-defined event
    if ( GetSpawnInCondition(NW_FLAG_DAMAGED_EVENT) )
        SignalEvent(oMe, EventUserDefined(EVENT_DAMAGED));
}


// Determine whether to switch to new attacker
int SwitchTargets(object oCurTarget, object oNewEnemy)
{
    return  GetIsObjectValid(oNewEnemy)  &&  oCurTarget != oNewEnemy  &&
            !GetFactionEqual(oNewEnemy)  &&                             // Ignore faction members since it was probably "accidental" damage.
            (GetHitDice(oNewEnemy) > GetHitDice(oCurTarget)  ||         // The new enemy is of a higher level, or
             GetTotalDamageDealt() > GetMaxHitPoints(OBJECT_SELF)/4);   // we just received more than 25% of our hp in damage
}

