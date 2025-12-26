// "Text appears when" the PC speaker is a drow or half-drow.

#include "prc_inc_racial"

int StartingConditional()
{
    object oPC = GetPCSpeaker();

    return  GetRacialType(oPC) == RACIAL_TYPE_DROW_FEMALE  || GetRacialType(oPC) == RACIAL_TYPE_DROW_MALE || GetRacialType(oPC) == RACIAL_TYPE_HALFDROW;
}

