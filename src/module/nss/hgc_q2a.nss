// reward for bringing back bandit head
#include "X0_I0_PARTYWIDE"
void main()
{
    object pc = GetPCSpeaker();
    object head = GetItemPossessedByParty(pc, "hgc_bandit_head");
    if (GetIsObjectValid(head))
    {
        DestroyObject(head);
        GiveGoldToAll(pc, 100);
    }
}
