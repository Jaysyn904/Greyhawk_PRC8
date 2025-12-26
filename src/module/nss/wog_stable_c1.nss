// return true if PC is mounted and could stable their horse

#include "x3_inc_horse"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    return HorseGetIsMounted(pc);
}
