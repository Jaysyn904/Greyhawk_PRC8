//::///////////////////////////////////////////////
//:: FileName sl_bohdon_rew
//:://////////////////////////////////////////////
/*
    Rewards PC Speaker for completing the Adaneth
    quest.
*/
//:://////////////////////////////////////////////
//:: Created By: Script Wizard (slightly modified)
//:: Created On: 7/23/2007 10:36:09 PM
//:://////////////////////////////////////////////
#include "nw_i0_tool"

void main()
{
    object oPC = GetPCSpeaker();

    // Give the speaker some XP
    RewardPartyXP(1000, oPC);

    // Remember that the speaker rescued us.
    SetLocalObject(OBJECT_SELF, "RESCUED_BY", oPC);

    // We have given our thanks.
    SetLocalObject(OBJECT_SELF, "Need_To_Thank", OBJECT_INVALID);
}

