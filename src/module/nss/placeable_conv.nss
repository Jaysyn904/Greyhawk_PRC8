// Starts a conversation with the creature that just used this placeable.
// (Same as nw_g0_convplac.)
// Goes in the OnUsed event.

void main()
{
    object oPC = GetLastUsedBy();
    ActionStartConversation(oPC);
}
