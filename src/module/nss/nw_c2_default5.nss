//::///////////////////////////////////////////////
//:: Default On Attacked
//:: NW_C2_DEFAULT5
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

#include "nw_i0_generic"
#include "hench_i0_ai"

//DMFI CODE ADDITIONS*****************************
int SafeFaction(object oCurrent, object oAttacker)
{
    // DMFI messed this up, causing "safe faction" to block all combats.
    // This flag will make sure combat is only interrupted if there us a bad
    // reputation with one of the "safe" factions (presumably caused by this
    // combat). --TK
    int bStopCombat = FALSE;


    // Note: waiting for Sophia to make SetStandardFactionReptuation to clear all personal reputation
    if ( GetStandardFactionReputation(STANDARD_FACTION_COMMONER, oAttacker) <= 10 )
    {
        SetStandardFactionReputation(STANDARD_FACTION_COMMONER, 80, oAttacker);
        bStopCombat = TRUE;
    }
    if ( GetStandardFactionReputation(STANDARD_FACTION_MERCHANT, oAttacker) <= 10 )
    {
        SetStandardFactionReputation(STANDARD_FACTION_MERCHANT, 80, oAttacker);
        bStopCombat = TRUE;
    }
    if ( GetStandardFactionReputation(STANDARD_FACTION_DEFENDER, oAttacker) <= 10 )
    {
        SetStandardFactionReputation(STANDARD_FACTION_DEFENDER, 80, oAttacker);
        bStopCombat = TRUE;
    }

    if ( bStopCombat )
    {
        AssignCommand(oAttacker, ClearAllActions());
        AssignCommand(oCurrent, ClearAllActions());
        SetLocalInt(oAttacker, "NW_G_Playerhasbeenbad", 10); // * Player bad
    }

    return bStopCombat;
}
//END DMFI CODE ADDITIONS*************************

void main()
{
    object oAttacker = GetLastAttacker();

    //DMFI CODE ADDITIONS*****************************
    if ( GetIsPC(oAttacker)  &&  1 == GetLocalInt(GetModule(), "dmfi_safe_factions") )
        if ( SafeFaction(OBJECT_SELF, oAttacker) )
        {
            SpeakString("DM ALERT:  Default non-hostile faction member attacked.  Player: "+GetName(oAttacker), TALKVOLUME_SILENT_SHOUT);
            SendMessageToAllDMs("DMFI Safe Faction setting is currently set to ignore.");
            SendMessageToPC(oAttacker, "Combat interrupted due to DMFI safe factions.");
            return;
        }
    //END DMFI CODE ADDITIONS****************************


    if ( !GetIsObjectValid(oAttacker)  ||
         GetArea(oAttacker) != GetArea(OBJECT_SELF) )
    {
        // Don't do anything, invalid attacker
    }
    else if ( GetFleeToExit() )
    {
        ActivateFleeToExit();
    }
    else if ( GetSpawnInCondition(NW_FLAG_SET_WARNINGS) )
    {
        // We give an attacker one warning before we attack
        // This is not fully implemented yet
        SetSpawnInCondition(NW_FLAG_SET_WARNINGS, FALSE);

        //Put a check in to see if this attacker was the last attacker
        //Possibly change the GetNPCWarning function to make the check
    }
    else if ( !GetIsFighting(OBJECT_SELF) )
    {
        // We're not fighting anyone else, so start fighting the attacker
        SetSummonHelpIfAttacked();

        // Our cover is blown, so don't bother with stealth.
        if ( GetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH) )
            SetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH, FALSE);

        if ( GetBehaviorState(NW_FLAG_BEHAVIOR_SPECIAL) )
        {
            DetermineSpecialBehavior(oAttacker);
            HenchDetermineSpecialBehavior(oAttacker);
        }
        else
        {
            DetermineCombatRound(oAttacker);
            HenchDetermineCombatRound(oAttacker);
        }

        //Shout Attack my target, only works with the On Spawn In setup
        SpeakString("NW_ATTACK_MY_TARGET", TALKVOLUME_SILENT_TALK);

        //Shout that I was attacked
        SpeakString("NW_I_WAS_ATTACKED", TALKVOLUME_SILENT_TALK);
    }


    if ( GetSpawnInCondition(NW_FLAG_ATTACK_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_ATTACKED));
	
	ExecuteScript("prc_npc_physatt", OBJECT_SELF);
}

