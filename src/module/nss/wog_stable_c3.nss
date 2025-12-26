// return true if PC is not mounted and does not have a horse in the stable

#include "x3_inc_horse"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    return !HorseGetIsMounted(pc) && !GetSkinInt(pc, "STABLED");
}
