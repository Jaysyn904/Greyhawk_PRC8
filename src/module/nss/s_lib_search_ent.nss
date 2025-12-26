// OnEnter event handler for the search triggers in GH library

void main()
{
    // Only fire for PCs.
    object oEnterer = GetEnteringObject();
    if ( !GetIsPC(oEnterer)  ||  GetIsDM(oEnterer)  ||  GetIsDMPossessed(oEnterer) )
        return;

    // Abort if the PC is currently searching for a book here.
    object oBookshelf = GetNearestObjectByTag("Bookshelf", OBJECT_SELF);
    if ( GetLocalInt(oBookshelf, "SearchActive_" + ObjectToString(oEnterer)) )
        return;

    // Start the library search conversation.
    AssignCommand(oBookshelf, ActionStartConversation(oEnterer, "", TRUE, FALSE));
}

