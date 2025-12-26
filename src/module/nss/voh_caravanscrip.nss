// teleports the party to Hommlet unless any member of oPC's party
// in the same area is level 5 or higher.
int CheckPartyTooHigh(object oPC);

// Jumps the caller to the supplied object.
void JumpMe(object oDestination);


void main()
{
    object oPC = GetPCSpeaker();
    object oArea = GetArea(oPC);

    // Make sure the party is low enough level.
    if ( CheckPartyTooHigh(oPC) )
    {
        // Inform the PC and abort.
        SpeakString("I'm sorry, but one of your party members is too powerful for this mission. They must leave the party.");
        return;
    }

    // Find the teleport destination.
    object oDestination = GetWaypointByTag("VoH_SpawnPoint");
    if ( GetArea(oDestination) == OBJECT_INVALID )
    {
        // Error. Let the DMs know.
        SendMessageToAllDMs("ERROR! Unable to find VoH_SpawnPoint for " + GetName(oPC) + ".");
        return;
    }

    // Loop through oPC's party.
    object oPartyMember = GetFirstFactionMember(oPC);
    while ( oPartyMember != OBJECT_INVALID )
    {
        // Only jump party members in the same area.
        if ( GetArea(oPartyMember) == oArea )
        {
            // Remember from where we came.
            SetLocalLocation(oPartyMember, "ls_stored_loc", GetLocation(oPartyMember));

            // set respawn
            FloatingTextStringOnCreature("Anchoring soul to the Chapel of Saint Cuthbert...", oPartyMember);
            SetLocalInt(oPartyMember, "ResPointInt", 7);

            // Jump.
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), oPartyMember);
            DelayCommand(3.0, AssignCommand(oPartyMember, JumpMe(oDestination)));
        }

        // Update the loop.
        oPartyMember = GetNextFactionMember(oPC);
    }
}


// Returns TRUE if any member of oPC's party in the same area is level 5 or higher.
int CheckPartyTooHigh(object oPC)
{
    object oArea = GetArea(oPC);

    // Loop through oPC's party.
    object oPartyMember = GetFirstFactionMember(oPC);
    while ( oPartyMember != OBJECT_INVALID )
    {
        // Check earned levels and current area.
        if ( GetXP(oPartyMember) >= 99000  &&  GetArea(oPartyMember) == oArea )
            return TRUE;

        oPartyMember = GetNextFactionMember(oPC);
    }

    // Nobody is too high a level.
    return FALSE;
}


// Jumps the caller to the supplied object.
void JumpMe(object oDestination)
{
    ClearAllActions();
    ActionJumpToObject(oDestination);
}

