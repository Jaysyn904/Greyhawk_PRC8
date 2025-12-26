///Wise's Generic Unsummon NPC Script///
//This is a generic Unsummoning of an NPC Speaker.  The Speaker will walk away,
//speak a line, and then teleport out.  Seems like there should be something
//like this but I can't find one.
// Put this under "Actions Taken" in the conversation editor.


void main()
{
    effect eVFX;
    object oSelf = OBJECT_SELF;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Have us perform a sequence of actions.
    ClearAllActions();
    ActionSpeakString("Fare thee well!");
    ActionMoveAwayFromObject(oPC);

    // Destroy an object (not fully effective until this script ends). As
    //speaker moves away, the timer will fire and he will unsommon

    eVFX = EffectVisualEffect(472);
    DelayCommand(8.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSelf));
    DelayCommand(8.0, DestroyObject(oSelf, 3.0));
}

