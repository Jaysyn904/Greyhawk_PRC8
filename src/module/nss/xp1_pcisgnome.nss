#include "prc_inc_racial"

// the PC is a gnome

int StartingConditional()
{
    int iResult;

    iResult = MyPRCGetRacialType(GetPCSpeaker()) == RACIAL_TYPE_GNOME;
    return iResult;
}
