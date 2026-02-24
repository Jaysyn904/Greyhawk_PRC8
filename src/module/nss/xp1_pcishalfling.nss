#include "prc_inc_racial"

// the PC is a halfling

int StartingConditional()
{
    return MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_HALFLING;
}
