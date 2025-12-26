//::///////////////////////////////////////////////
//:: Associate: On Dialogue
//:: NW_CH_AC4
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Determines the course of action to be taken
    by the generic script after dialogue or a
    shout is initiated.
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Oct 24, 2001
//:://////////////////////////////////////////////
//:: Adapted for WoG's AI -- The Krit, August 2012
//:://////////////////////////////////////////////


#include "hench_i0_hensho"


// This function checks to make sure no dehibilating effects are on the
// caller that should block talking.
int AbleToTalk();
int AbleToTalk()
{
    // A fast check, but sometimes gives false negatives.
    // (The dying system will sometimes leave a player in a noncommandable state?)
    if ( GetCommandable() )
        return TRUE;

    // Not commandable, so check for the specific effects that block talking.
    return  !GetIsDead(OBJECT_SELF)               &&
            !GetHasEffect(EFFECT_TYPE_CONFUSED)   &&
            !GetHasEffect(EFFECT_TYPE_DOMINATED)  &&
            !GetHasEffect(EFFECT_TYPE_PETRIFY)    &&
            !GetHasEffect(EFFECT_TYPE_PARALYZE)   &&
            !GetHasEffect(EFFECT_TYPE_STUNNED)    &&
            !GetHasEffect(EFFECT_TYPE_FRIGHTENED);
}


void main()
{
    object oShouter = GetLastSpeaker();


    //DMFI CODE ADDITIONS BEGIN HERE
    if ( GetIsPC(oShouter)  &&  !GetIsInCombat() )
        ExecuteScript("dmfi_voice_exe", OBJECT_SELF);
    //DMFI CODE ADDITIONS END HERE



    // Abort if we cannot respond to shouts.
    if ( !AbleToTalk() )
        return;


    int nMatch = GetListenPatternNumber();
    if ( nMatch != -1 )
    {
        // listening pattern matched
        object oMaster = GetMaster();
        if ( oMaster != OBJECT_INVALID  &&  oMaster == oShouter )
        {
            SetCommandable(TRUE);
            HenchChRespondToShout(oShouter, nMatch);
        }
    }
    else if ( GetCurrentAction() != ACTION_OPENLOCK )
    {
        ClearAllActions();
        BeginConversation();
    }


    // Signal user-defined event
    if ( GetSpawnInCondition(NW_FLAG_ON_DIALOGUE_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_DIALOGUE));
}

