//Conditional to see if player or party has an average level of 6 or greater to
//be eligible for quests

int StartingConditional()
{
    // Get the PC who is involved in this conversation
    object oPC = GetPCSpeaker();

    // The PC's party's average level must be at least 6.
    if ( GetFactionAverageLevel(oPC) < 6 )
        return FALSE;

    // If we make it this far, we have passed all tests.
    return TRUE;
}

