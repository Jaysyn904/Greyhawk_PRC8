void main()
{
    object oPortal = OBJECT_SELF;
    object oUser = GetLastUsedBy();

    // Only fire once.
    // (In case a second PC clicks before this portal self-destructs.)
    if ( GetLocalInt(oPortal, "DoOnce") )
        return;
    SetLocalInt(oPortal, "DoOnce", TRUE);

    // Find the destination of this portal.
    object oDestination = GetObjectByTag(GetLocalString(OBJECT_SELF, "DESTINATION"));
    // Jump the user to the destination.
    AssignCommand(oUser, ClearAllActions());
    AssignCommand(oUser, JumpToObject(oDestination));

    // Single-use portal, so self-destruct.
    DestroyObject(OBJECT_SELF, 0.9);
}

