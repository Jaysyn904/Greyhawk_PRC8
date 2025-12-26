// Mord ports party to the Abyss

// Teleports the members of oPC's party to the 21st Layer.
void PortPCs(object oPC);


void main()
{
    SpeakString("Pray to whatever gods you hold dear, for you are in their hands now!");

    // Have some nice visuals.
    ActionCastFakeSpellAtLocation(SPELL_MORDENKAINENS_DISJUNCTION,
                                  GetLocation(GetObjectByTag("WP_SextantRecall")));
    // Everyone out!
    object oPC = GetPCSpeaker();
    ActionDoCommand(PortPCs(oPC));
    // Non-interruptable.
    SetCommandable(FALSE);
}


// Teleports the party from Circle of Eight to Abyss.
void PortPCs(object oPC)
{
    object oArea = GetArea(oPC);
    object oTarget = GetWaypointByTag("WP_AbyssEntrance");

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

    // Not needed since Mord isn't going (typical wizard)
    //DestroyObject(OBJECT_SELF, 0.5);
}

