void main()
{
    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Have us perform a sequence of actions.
    ClearAllActions();
    ActionMoveToObject(GetNearestObjectByTag("AdaHouse_Ext"));
    ActionWait(10.0);
    ActionUnlockObject(GetNearestObjectByTag("AdaHouse_Ext"));
    ActionOpenDoor(GetNearestObjectByTag("AdaHouse_Ext"));
    ActionSpeakString("Would you mind going in first?  I'm afraid they still might be in there.");
    ActionForceFollowObject(oPC);
}

