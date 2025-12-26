// Starts a private conversation with the creature that just used this placeable.
// Goes in the OnUsed event.

void main()
{
    ActionStartConversation(GetLastUsedBy(), "", TRUE, FALSE);
}
