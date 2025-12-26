#include "wog_horse_inc"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    object horse = GetLocalObject(pc, "WOG_HORSE_TMP");
    if ( !GetIsObjectValid(horse) )
        return FALSE;
    // paladin and BG mounts cannot have appearance changed
    if (GetIsPaladinMount(horse))
        return FALSE;
    if (GetIsBlackguardMount(horse))
        return FALSE;
    return TRUE;
}

