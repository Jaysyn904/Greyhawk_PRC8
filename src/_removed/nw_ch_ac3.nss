//::///////////////////////////////////////////////
//:: Associate: End of Combat End
//:: NW_CH_AC3
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Calls the end of combat script every round
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Oct 16, 2001
//:: Modified By: Deva Winblood
//:: Modified On: Jan 4th, 2008
//:: Added Support for Mounted Combat Feat Support
//:://////////////////////////////////////////////
//:: Adapted for WoG's AI -- The Krit, August 2012
//:://////////////////////////////////////////////


#include "hench_i0_ai"
#include "X2_inc_spellhook"


void main()
{
    DeleteLocalInt(OBJECT_SELF, "AIIntruder");

    if ( !GetLocalInt(GetModule(), "X3_NO_MOUNTED_COMBAT_FEAT") )
    {   // Delete variables on target for mounted combat
        DeleteLocalInt(OBJECT_SELF, "bX3_LAST_ATTACK_PHYSICAL");
        DeleteLocalInt(OBJECT_SELF, "nX3_HP_BEFORE");
        DeleteLocalInt(OBJECT_SELF, "bX3_ALREADY_MOUNTED_COMBAT");
    }

    if ( GetBehaviorState(NW_FLAG_BEHAVIOR_SPECIAL) )
        HenchDetermineSpecialBehavior();
    else if ( !GetSpawnInCondition(NW_FLAG_SET_WARNINGS) )
       HenchmenCombatRound();


    if(GetSpawnInCondition(NW_FLAG_END_COMBAT_ROUND_EVENT))
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_END_COMBAT_ROUND));

    // Check if concentration is required to maintain this creature
    X2DoBreakConcentrationCheck();
}

