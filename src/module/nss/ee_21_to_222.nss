//Porting PCs from 21st to 22nd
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

    // Find the location to which to teleport.
    oTarget = GetWaypointByTag("EE_222_Abyss");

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
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oParty);
            DelayCommand(3.0, AssignCommand(oParty, ClearAndJumpToObject(oTarget)));
        }

        // Update the loop.
        oParty = GetNextFactionMember(oPC, FALSE);
    }
}


