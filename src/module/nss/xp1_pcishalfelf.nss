#include "prc_inc_racial"

// the PC is a half-elf

int StartingConditional()
{
    int iResult;

    iResult = MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_HALFELF;
    return iResult;
}
