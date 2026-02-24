#include "prc_inc_racial"

// checks to see if the PC is an elf

int StartingConditional()
{
    int iResult;

    iResult = MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_ELF;
    return iResult;
}
