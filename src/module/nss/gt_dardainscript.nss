// Dardain's library search (GToI prelude)Script
//(minus the non-interruptable part)

//Put this on action taken in the conversation editor

void main()
{
    object oPC = GetPCSpeaker();

    // Look around.
    ActionPlayAnimation(ANIMATION_LOOPING_LOOK_FAR, 1.0f, 2.0f);
    ActionPlayAnimation(ANIMATION_FIREFORGET_HEAD_TURN_LEFT);
    ActionPlayAnimation(ANIMATION_FIREFORGET_HEAD_TURN_RIGHT);

    // Try the bookshelf.
    ActionMoveToObject(GetObjectByTag("GTI_BookShelf"));
    ActionSpeakString("I think it was over here....");
    ActionWait(5.0f);

    // Maybe not...
    ActionPlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 2.0f);
    ActionPlayAnimation(ANIMATION_FIREFORGET_READ);
    ActionSpeakString("No, that's not it....");

    // Try the other bookshelf.
    ActionMoveToObject(GetObjectByTag("GTI_Bookshelf2"));
    ActionSpeakString("I think it was over here, if memory serves...");
    ActionWait(5.0f);

    // Keep trying.
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0f, 2.0f);
    ActionSpeakString("No, definitely not Gastronomy Exotica....");
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 2.0f);
    ActionPlayAnimation(ANIMATION_FIREFORGET_READ);

    // Found it!
    ActionSpeakString("Ah-Ha!  Here we are!  This may be what you were looking for, yes?");
    ActionMoveToObject(oPC);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 2.0f);
    ActionGiveItem(GetItemPossessedBy(OBJECT_SELF, "specialbook001"), oPC);

    // Make this not interruptable.
    ActionDoCommand(SetCommandable(TRUE));
    SetCommandable(FALSE);
}

