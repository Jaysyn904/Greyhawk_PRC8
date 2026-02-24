#include "prc_inc_racial"

// the PC is a half-orc

int StartingConditional()
{
    int iResult;

    iResult = MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_HALFORC;
    return iResult;
}
