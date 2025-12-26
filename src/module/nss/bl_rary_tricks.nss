// Clears all actions and jumps the caller to the provided object.
// (Useful when this needs to be delayed.)
void ClearAndJumpToObject(object oDestination);
void ClearAndJumpToObject(object oDestination)
{
    ClearAllActions();
    JumpToObject(oDestination);
}


void main()
{
    object oParty;
    object oArea;
    effect eVFX;
    object oTarget;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Have us perform a sequence of actions.
    ClearAllActions();
    ActionSpeakString("Fool! Now you shall taste my power!", TALKVOLUME_SHOUT);

    // Have us fake-cast Wail of the Banshee.
    ActionCastFakeSpellAtObject(SPELL_WAIL_OF_THE_BANSHEE, oPC);

    // Find the location to which to teleport.
    oTarget = GetWaypointByTag("WP_AbyssEntrance");

    // Teleport the PC's party (only those in the same area, though).
    eVFX = EffectVisualEffect(VFX_IMP_UNSUMMON);
    oArea = GetArea(oPC);
    // Loop through the PC's party.
    oParty = GetFirstFactionMember(oPC, FALSE);
    while ( oParty != OBJECT_INVALID )
    {
        // Only teleport those in the same area.
        if ( GetArea(oParty) == oArea )
        {
            ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oParty));
            ActionDoCommand(DelayCommand(3.0, AssignCommand(oParty, ClearAndJumpToObject(oTarget))));
        }

        // Update the loop.
        oParty = GetNextFactionMember(oPC, FALSE);
    }
}

