// TRUE: party has HGC message but not head
#include "X0_I0_PARTYWIDE"
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object msg = GetItemPossessedByParty(pc, "hgc_message");
    if (GetIsObjectValid(msg))
        return TRUE;
    return FALSE;
}
