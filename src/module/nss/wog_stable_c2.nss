// return true if the PC has a horse in the stable

#include "x3_inc_horse"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    return GetSkinInt(pc, "STABLED");
}
