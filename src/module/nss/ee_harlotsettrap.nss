void main()
{
    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Have us perform a sequence of actions.
    ClearAllActions();
    ActionForceFollowObject(oPC);
}

