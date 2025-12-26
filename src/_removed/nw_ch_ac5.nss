//::///////////////////////////////////////////////
//:: Associate On Attacked
//:: NW_CH_AC5
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    If already fighting then ignore, else determine
    combat round
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Oct 16, 2001
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Modified By: Deva Winblood
//:: Modified On: Jan 4th, 2008
//:: Added Support for Mounted Combat Feat Support
//:://////////////////////////////////////////////

#include "hench_i0_ai"

void main()
{
    if ( !GetLocalInt(GetModule(),"X3_NO_MOUNTED_COMBAT_FEAT") )
    { // set variables on target for mounted combat
        SetLocalInt(OBJECT_SELF, "bX3_LAST_ATTACK_PHYSICAL", TRUE);
        SetLocalInt(OBJECT_SELF, "nX3_HP_BEFORE", GetCurrentHitPoints(OBJECT_SELF));
    }

    object oAttacker = GetLastAttacker();
    if ( !GetIsObjectValid(oAttacker)  ||
         GetArea(oAttacker) != GetArea(OBJECT_SELF) )
    {
        // Don't do anything; invalid attacker.
        return;
    }

    SpeakString("NW_I_WAS_ATTACKED", TALKVOLUME_SILENT_TALK);

    if ( !GetAssociateState(NW_ASC_IS_BUSY)  &&  !GetIsFighting(OBJECT_SELF) )
        if ( !GetAssociateState(NW_ASC_MODE_STAND_GROUND) )
        {
            SetCommandable(TRUE);

            // Our cover is blown, so don't bother with stealth.
            if ( GetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH) )
                SetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH, FALSE);

            if ( GetAssociateState(NW_ASC_MODE_DEFEND_MASTER))
            {
                object oTarget = GetLastAttacker(GetMaster());
                if ( GetIsObjectValid(oTarget) )
                    oAttacker = oTarget;
            }

            DetermineCombatRound(oAttacker);
            HenchDetermineCombatRound(oAttacker);
        }

    if ( GetSpawnInCondition(NW_FLAG_ATTACK_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_ATTACKED));
}

