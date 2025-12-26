// true when horses are disabled
#include "wog_horse_inc"
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if ( HorseGetIsMounted(pc) )
        return FALSE;
    return !GetLocalInt(GetModule(), "HORSE_ENABLED");
}
