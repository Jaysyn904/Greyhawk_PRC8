//::///////////////////////////////////////////////
//:: FileName flodin1
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 5/7/2007 10:24:22 PM
//:://////////////////////////////////////////////

#include "prc_inc_racial"

int StartingConditional()
{
    // Get the PC who is involved in this conversation
    object oPC = GetPCSpeaker();

    // The PC must be one of the listed races.
    if ( MyPRCGetRacialType(oPC) != RACIAL_TYPE_DWARF )
        return FALSE;

    // If we make it this far, we have passed all tests.
    return TRUE;
}
