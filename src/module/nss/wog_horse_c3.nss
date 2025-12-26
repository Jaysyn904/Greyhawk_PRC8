// returns true if mounted
#include "wog_horse_inc"
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if ( HorseGetIsMounted(pc) )
        return TRUE;
    return FALSE;
}
