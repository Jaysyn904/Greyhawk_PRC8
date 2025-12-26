// Mordenkainen teleports the party to Pandemonium.

// Teleports the members of oPC's party to the entrance of Pandy.
void PortPCs(object oPC);


void main()
{

    // Have some nice visuals.
    ActionCastFakeSpellAtLocation(SPELL_NATURES_BALANCE,
                                  GetLocation(GetObjectByTag("WP_SextantRecall")));
    // Everyone out!
    object oPC = GetPCSpeaker();
    ActionDoCommand(PortPCs(oPC));
    // Non-interruptable.
    SetCommandable(FALSE);
}


// Teleports the members of oPC's party to Pandy.
void PortPCs(object oPC)
{
    object oArea = GetArea(oPC);
    object oTarget = GetWaypointByTag("EE_PandyEntrance");

    // Iterate through the PCs in the party.
    // (NPCs will follow since there is an area change.)
    object oParty = GetFirstFactionMember(oPC);
    while ( GetIsObjectValid(oParty) )
    {
        if ( GetArea(oParty) == oArea )
        {
            // Off to Pandy with you!
            AssignCommand(oParty, ClearAllActions());
            AssignCommand(oParty, JumpToObject(oTarget));
        }
        // Next!
        oParty = GetNextFactionMember(oPC);
    }

    // We're done here.  Mord is now in Astral Plane.
    DestroyObject(OBJECT_SELF, 0.5);
}

