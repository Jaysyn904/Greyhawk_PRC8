void main()
{
    object oActor;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_MoathouseDoor__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_MoathouseDoor__" + GetTag(OBJECT_SELF), TRUE);

    // Have Ominous Door strike up a conversation with the PC.
    oActor = GetNearestObjectByTag("VoH_AncientDoor", oPC);
    AssignCommand(oActor, ActionStartConversation(oPC, "voh_toeedoor", TRUE, FALSE));
}

