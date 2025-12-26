#include "x0_i0_partywide"


int StartingConditional()
{
    // Get the PC who is involved in this conversation
    object oPC = GetPCSpeaker();

    // The PC's party must possess Dragon Eggs.
    if ( !GetIsItemPossessedByParty(oPC, "DMW_DragonEggItem") )
        return FALSE;

    // If we make it this far, we have passed all tests.
    return TRUE;
}
