//This is the standard sea-based travel script.  It transports the player or
//party, and also includes a random sea encounter based on a percentage.  Note
// the encounter requires to be pre-made, and the randomness is a % it will occur

void main()
{
    object oPC = GetPCSpeaker();
    object oArea = GetArea(oPC);
    location lTarget;

    // Determine where the party will end up.
    if ( d100() > 0 )
        lTarget = GetLocation(GetWaypointByTag("CairnHills_Boat_WP"));
    else
        lTarget = GetLocation(GetWaypointByTag("PirateAttack_WP"));

    // Loop through the party members.
    object oTarget = GetFirstFactionMember(oPC, FALSE);
    while ( GetIsObjectValid(oTarget) )
    {
        // Party members are only affected if they are in the same area.
        if  ( GetArea(oTarget) == oArea )
        {
            // Send this member to the destination.
            AssignCommand(oTarget, ClearAllActions());
            AssignCommand(oTarget, ActionJumpToLocation(lTarget));
        }

        oTarget = GetNextFactionMember(oPC, FALSE);
    }
}
