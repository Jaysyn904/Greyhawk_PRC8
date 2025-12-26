void main()
{
    object oActor;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Only fire once.
    if ( GetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Have "bl_rary" perform a sequence of actions.
    oActor = GetObjectByTag("bl_rary");
    AssignCommand(oActor, ClearAllActions());
    AssignCommand(oActor, ActionSpeakString("Come, sit beside me by the fire.  I have been waiting for you."));
    AssignCommand(oActor, ActionWait(1.0));
    AssignCommand(oActor, ActionSit(GetNearestObjectByTag("NW_CHAIR_1")));
}

