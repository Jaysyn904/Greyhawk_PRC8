// TRUE: has bandit head from Gnarley
// check if has bandit head
#include "X0_I0_PARTYWIDE"
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if (GetIsObjectValid(GetItemPossessedByParty(pc, "hgc_bandit_head")))
        return TRUE;
    return FALSE;
}
