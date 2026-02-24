#include "prc_inc_racial"

// the PC is a dwarf

int StartingConditional()
{
    int iResult;

    iResult = MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_DWARF;
    return iResult;
}
