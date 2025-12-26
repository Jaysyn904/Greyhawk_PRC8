// The Seer teleports the party to Urnst.

// Put this on action taken in the conversation editor.


// Teleports the members of oPC's party to the Seer's room in Urnst.
void PortPCs(object oPC);


void main()
{
    // Already in the conversation file; don't need it twice:
    //SpeakString("SHH!  This could get bumpy!  Hang on!");

    // Have some nice visuals.
    ActionCastFakeSpellAtLocation(SPELL_NATURES_BALANCE,
                                  GetLocation(GetObjectByTag("GT_Portal01")));
    // Everyone out!
    object oPC = GetPCSpeaker();
    ActionDoCommand(PortPCs(oPC));
    // Non-interruptable.
    SetCommandable(FALSE);
}


// Teleports the members of oPC's party to the Seer's room in Urnst.
void PortPCs(object oPC)
{
    object oArea = GetArea(oPC);
    object oTarget = GetWaypointByTag("GT_SeersRoom");

    // Iterate through the PCs in the party.
    // (NPCs will follow since there is an area change.)
    object oParty = GetFirstFactionMember(oPC);
    while ( GetIsObjectValid(oParty) )
    {
        if ( GetArea(oParty) == oArea )
        {
            // Off to Urnst with you!
            AssignCommand(oParty, ClearAllActions());
            AssignCommand(oParty, JumpToObject(oTarget));
        }
        // Next!
        oParty = GetNextFactionMember(oPC);
    }

    // We're done here. Our copy in Urnst will take over.
    DestroyObject(OBJECT_SELF, 0.5);
}

