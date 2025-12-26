// TRUE: party has hill giant chief head
#include "X0_I0_PARTYWIDE"
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if (GetIsObjectValid(GetItemPossessedByParty(pc, "hgc_nosnra_head")))
        return TRUE;
    return FALSE;
}
