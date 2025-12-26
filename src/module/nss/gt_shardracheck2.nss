//::///////////////////////////////////////////////
//:: FileName gt_shardracheck2
//:://////////////////////////////////////////////
//:: Dialog conditional:
//:: Returns TRUE if the PC speaker is human and
//:: has a base strength of at least 25.
//:://////////////////////////////////////////////

#include "prc_inc_racial"

int StartingConditional()
{
    object oPC = GetPCSpeaker();

    return MyPRCGetRacialType(oPC) == RACIAL_TYPE_HUMAN  &&
           GetAbilityScore(oPC, ABILITY_STRENGTH, TRUE) >= 25;
}

