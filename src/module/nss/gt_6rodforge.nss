// "Actions taken" script for the forging of magic rods I through VI.


// Local variable name; defined as a constant to prevent typos.
const string FOUND_ROD = "MordTookMagicRod";


// Destroys the magic rods in oPC's possession.
void TakeRods(object oPC);
// Gives the fused rods to oPC.
void FuseRods(object oPC);
// Utility function to allow certain commands to be called on a delay.
void Command(object oPlaceholder);
void Command(object oPlaceholder)
{ }


// -----------------------------------------------------------------------------
void main()
{
    object oPC = GetPCSpeaker();

    // We need to do something in the middle of this conversation.
    ClearAllActions(); // I'm surprised this is needed, but if it works, it works.
    ActionPauseConversation();

    // Animate retrieving the rods.
    ActionMoveToObject(oPC);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 1.0);
    ActionDoCommand(TakeRods(oPC));

    // Mord thinks for a moment as he looks at the 6 rods.
    ActionPlayAnimation(ANIMATION_LOOPING_PAUSE2, 1.0, 1.0);
    ActionWait(2.5);

    // Proceed to the next stage.
    ActionDoCommand(FuseRods(oPC));
}


// -----------------------------------------------------------------------------
// Destroys the magic rods in oPC's possession.
void TakeRods(object oPC)
{
    string sTag;    // Set in the loop.

    // Locate rods possessed by oPC.
    object oItem = GetFirstItemInInventory(oPC);
    while ( oItem != OBJECT_INVALID )
    {
        sTag = GetTag(oItem);
        if ( GetStringLeft(sTag, 8) == "MagicRod" )
        {
            // Found a rod. Make sure it's one of the six.
            sTag = GetSubString(sTag, 8, 4); // This should be the number, e.g. "I" or "III".
            if ( sTag == "I"   ||  sTag == "II"  ||  sTag == "III"  ||
                 sTag == "IV"  ||  sTag == "V"   ||  sTag == "VI" )
            {
                // Destroy the rod and record that this one was found.
                DestroyObject(oItem);
                SetLocalInt(oPC, FOUND_ROD + sTag, TRUE);
            }
        }
        // Update the loop.
        oItem = GetNextItemInInventory(oPC);
    }
}


// -----------------------------------------------------------------------------
// Gives the fused rods to oPC.
void FuseRods(object oPC)
{
    object oSelf = OBJECT_SELF; // For efficiency.

    // Double check that we did take all six rods from oPC.
    // (Some sneaky player might try to drop one on us...)
    if ( !GetLocalInt(oPC, FOUND_ROD + "I")    ||  !GetLocalInt(oPC, FOUND_ROD + "II")  ||
         !GetLocalInt(oPC, FOUND_ROD + "III")  ||  !GetLocalInt(oPC, FOUND_ROD + "IV")  ||
         !GetLocalInt(oPC, FOUND_ROD + "V")    ||  !GetLocalInt(oPC, FOUND_ROD + "VI") )
    {
        // Missing a rod. We are not fooled.
        SpeakString("Something seems to be missing here...");
        // Break the conversation. Not sure how well this works.
        // (Someone might need to write a new convo branch to handle this case.)
        ActionResumeConversation();
        ActionDoCommand(ClearAllActions());
        AssignCommand(oPC, ClearAllActions());
        return;
    }
    // Clear the flags.
    DeleteLocalInt(oPC, FOUND_ROD + "I");   DeleteLocalInt(oPC, FOUND_ROD + "II");
    DeleteLocalInt(oPC, FOUND_ROD + "III"); DeleteLocalInt(oPC, FOUND_ROD + "IV");
    DeleteLocalInt(oPC, FOUND_ROD + "V");   DeleteLocalInt(oPC, FOUND_ROD + "VI");

    // Make a typical wizard disclaimer.
    SpeakString("This is an ancient magic... I'm not quite sure....");

    // Visual pizzazz. What would be better than Mord's Dis for this occasion?
    ActionCastFakeSpellAtObject(SPELL_MORDENKAINENS_DISJUNCTION, oSelf);
    // Having more than one fake spell tends to disturb the Force, so we'll just
    // throw in some extra visual effects instead.
    effect eVisuals = EffectVisualEffect(VFX_IMP_RESTORATION_GREATER);
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVisuals, oSelf));
    // And some audial pizzazz as well. (Some neat metal banging sounds.)
    DelayCommand(1.0, SoundObjectPlay(GetObjectByTag("EE_BladeClangs")));
    // Alternative: play a sound resource instead of an object.
    //DelayCommand(1.0, PlaySound("as_cv_potclang2")); // Or whatever the sound resource is called.

    // Give the resulting rod to the PC.
    ActionMoveToObject(oPC);    // In case oPC started wandering.
    ActionGiveItem(GetItemPossessedBy(oSelf, "RodofSevenPartsVI"), oPC);
    // Alternative: create a new item (and don't have Mord possess one).
    //ActionDoCommand(Command(CreateItemOnObject("Rod ResRef goes here", oPC)));

    // Resume the conversation.
    ActionResumeConversation();
}
