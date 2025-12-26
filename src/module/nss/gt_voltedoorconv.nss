// OnAreaTransitionClick event handler that starts a conversation instead of
// sending the clicker through the area transition.

void main()
{
    ActionStartConversation(GetClickingObject(), "", TRUE, FALSE);
}

