//::///////////////////////////////////////////////
//:: FileName sl_bohdon_rew
//:://////////////////////////////////////////////
/*
    Rewards PC Speaker for completing the Bohdon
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
    RewardPartyXP(8000, oPC);

    // Give the speaker the items
    CreateItemOnObject("sl_lyndontoken", oPC);

    // Remember that the speaker rescued us.
    SetLocalObject(OBJECT_SELF, "RESCUED_BY", oPC);

    // We have given our thanks.
    SetLocalObject(OBJECT_SELF, "Need_To_Thank", OBJECT_INVALID);
}

