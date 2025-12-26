// The Seer of Urnst reads the book and heads to a side room.

// Put this on action taken in the conversation editor.


// Resumes the scene after oPC follows the Seer to the side room.
void SecondPart(object oPC);
// Resumes the scene after oPC closes oCurtain.
void ThirdPart(object oPC, object oCurtain);


void main()
{
    object oPC = GetPCSpeaker();

    // Begin reading the book.
    SetFacingPoint(GetPosition(oPC));
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 1.0);
    ActionEquipItem(GetItemPossessedBy(OBJECT_SELF, "ZEP_BOOK"), INVENTORY_SLOT_RIGHTHAND);
    ActionWait(3.0);

    // Idle commentary.
    ActionSpeakString("I need to take a moment to study this. There is more here than I expected.");
    ActionWait(8.0);
    ActionSpeakString("Very interesting.... And all this time... It's been there...");
    ActionWait(3.0);

    // Move to the side room.
    ActionPlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD);
    ActionSpeakString("Well, I have another propostion for you.  If interested, follow me. Discreetly.");
    ActionMoveToObject(GetObjectByTag("GT_SeersRug"));

    // Wait for the PC to follow.
    ActionDoCommand(SecondPart(oPC));
    // Not interruptable.
    SetCommandable(FALSE);
}


// Resumes the scene after oPC follows the Seer to the side room.
void SecondPart(object oPC)
{
    // Restore commandability.
    SetCommandable(TRUE);

    // Make sure we're ready to conitnue.
    if ( !GetObjectSeen(oPC)  ||  GetDistanceToObject(oPC) > 5.0 )
    {
        // Wait for the PC.
        ActionWait(3.0);
        ActionDoCommand(SecondPart(oPC));
        // Not interruptable.
        SetCommandable(FALSE);
        return;
    }

    // Wait for the curtain to be closed.
    ActionSpeakString("Close the cutains, please....");
    // Wait for the PC to follow.
    ActionDoCommand(ThirdPart(oPC, GetNearestObject(OBJECT_TYPE_DOOR)));
    // Not interruptable.
    SetCommandable(FALSE);
}


// Resumes the scene after oPC closes oCurtain.
void ThirdPart(object oPC, object oCurtain)
{
    // Restore commandability.
    SetCommandable(TRUE);

    // Make sure we're ready to conitnue.
    if ( !GetObjectSeen(oPC)  ||  GetIsOpen(oCurtain) )
    {
        // Wait for the PC.
        ActionWait(3.0);
        ActionDoCommand(ThirdPart(oPC, oCurtain));
        // Not interruptable.
        SetCommandable(FALSE);
        return;
    }

    ActionSpeakString("Now, let us talk seriously... about your future.");
    ActionWait(6.0);
    ActionStartConversation(oPC, "", FALSE, FALSE);
    // This last part is interruptable, in case the PC initiates the dialog quickly.
}

