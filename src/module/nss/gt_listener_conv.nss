//::///////////////////////////////////////////////
//:: gt_listener_conv
//::
//:: OnConversation event handler for the orb's listener.
//:://////////////////////////////////////////////
/*
    Reacts to any of the command words:
    ALRASTIL, IXAM, MYRG, PENTUKO
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: May 21, 2007
//:://////////////////////////////////////////////


// Spawns the creature called forth by the command word sCommand after waiting
// fDelay seconds.
// sCommand must be in all caps.
void SpawnCreature(string sCommand, object oSummoner, float fDelay=0.0);

// Handles the consequences of speaking enough words.
// Will not destroy OBJECT_SELF until at least fDelay seconds have passed.
void DoReward(float fDelay);


// -----------------------------------------------------------------------------


void main()
{
    object oSpeaker = GetLastSpeaker();

    // Abort if this was not a matched string.
    if ( GetListenPatternNumber() == -1 )
        return;

    // Abort if we are scheduled for destruction.
    if ( GetLocalInt(OBJECT_SELF, "SELF_DESTRUCT_INITIATED") )
        return;

    // Abort if the speaker is not close enough to the orb.
    if ( !GetIsInSubArea(oSpeaker, GetLocalObject(OBJECT_SELF, "ListeningZone")) )
        return;

    // React to the command words.
    // For now, we'll react to command words embedded in other words because...
    // well, because it's unlikely to happen by accident, it would take a
    // significant bit of extra scripting to do otherwise, and it's amusing. :)

    // There are no command words in matched substring 0.

    // Matched substring 1 is a command word, but not necessarily in CAPS.
    SpawnCreature(GetStringUpperCase(GetMatchedSubstring(1)), oSpeaker);

    // Any additional command words need to be parsed from matched substring 2.
    string sText = GetStringUpperCase(GetMatchedSubstring(2));

    // Check for occurrences of "ALRASTIL".
    int nFound = FindSubString(sText, "ALRASTIL");
    while ( nFound >= 0 )
    {
        // Found one!
        SpawnCreature("ALRASTIL", oSpeaker, IntToFloat(nFound)/32.0);
        nFound = FindSubString(sText, "ALRASTIL", nFound+8); // Start looking after the second "L".
    }

    // Check for occurrences of "IXAM".
    nFound = FindSubString(sText, "IXAM");
    while ( nFound >= 0 )
    {
        // Found one!
        SpawnCreature("IXAM", oSpeaker, IntToFloat(nFound)/32.0);
        nFound = FindSubString(sText, "IXAM", nFound+4); // Start looking after the "M".
    }

    // Check for occurrences of "MYRG".
    nFound = FindSubString(sText, "MYRG");
    while ( nFound >= 0 )
    {
        // Found one!
        SpawnCreature("MYRG", oSpeaker, IntToFloat(nFound)/32.0);
        nFound = FindSubString(sText, "MYRG", nFound+4); // Start looking after the "G".
    }

    // Check for occurrences of "PENTUKO".
    nFound = FindSubString(sText, "PENTUKO");
    while ( nFound >= 0 )
    {
        // Found one!
        SpawnCreature("PENTUKO", oSpeaker, IntToFloat(nFound)/32.0);
        nFound = FindSubString(sText, "PENTUKO", nFound+7); // Start looking after the "O".
    }

    // Once all that is done, see if anything special happens (like a door unlocking).
    DoReward(IntToFloat(GetStringLength(sText)) / 32.0);
}


// -----------------------------------------------------------------------------


// Wrapper function to create an item on the ground at oLocator's location.
// NOT in its inventory, as other functions might do.
void CreateItemVoid(string sResRef, object oLocator);
void CreateItemVoid(string sResRef, object oLocator)
{
    CreateObject(OBJECT_TYPE_ITEM, sResRef, GetLocation(oLocator));
}


// Creates the indicated creature at the indicated location, and has it attack
// the indicated target.
void CreateAndAttack(string sCommand, location lTarget, object oAttack);
void CreateAndAttack(string sCommand, location lTarget, object oAttack)
{
    // Convert the command to a ResRef.
    if ( "ALRASTIL" == sCommand )
        sCommand = "gt_icetoad";
    else if ( "IXAM" == sCommand )
        sCommand = "gt_carnoape";
    else if ( "MYRG" == sCommand )
        sCommand = "gt_owlbear";
    else if ( "PENTUKO" == sCommand )
        sCommand = "gt_minotaur";

    // Create the creature and have it attack.
    object oSpawn = CreateObject(OBJECT_TYPE_CREATURE, sCommand, lTarget);
    DelayCommand(1.0, AssignCommand(oSpawn, ActionAttack(oAttack)));
}


// Spawns the creature called forth by the command word sCommand after waiting
// fDelay seconds.
// sCommand must be in all caps.
void SpawnCreature(string sCommand, object oSummoner, float fDelay=0.0)
{
    object oSelf = OBJECT_SELF;

    // Spawn a creature to attack the PC.
    // (Since this is summoning, I'm thinking no amount of stealth should help.)
    location lTarget = GetLocation(GetWaypointByTag("WP_" + sCommand));
    DelayCommand(fDelay, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                    EffectVisualEffect(VFX_FNF_SUMMON_MONSTER_2), lTarget));
    DelayCommand(1.5 + fDelay, CreateAndAttack(sCommand, lTarget, oSummoner));

    // Record this summoning.
    SetLocalInt(oSelf, sCommand, 1 + GetLocalInt(oSelf, sCommand));
    // In case everyone retreats.
    DelayCommand(600.0, SetLocalInt(oSelf, sCommand, GetLocalInt(oSelf, sCommand) - 1));
}


// Handles the consequences of speaking enough words.
// Will not destroy OBJECT_SELF until at least fDelay seconds have passed.
void DoReward(float fDelay)
{
    object oSelf = OBJECT_SELF;
    float fLongDelay = fDelay + 3.0;

    // Get the counts of creatures spawned.
    int nCountA = GetLocalInt(oSelf, "ALRASTIL");
    int nCountI = GetLocalInt(oSelf, "IXAM");
    int nCountM = GetLocalInt(oSelf, "MYRG");
    int nCountP = GetLocalInt(oSelf, "PENTUKO");

    // Check that at least four words have been spoken.
    if ( nCountA + nCountI + nCountM + nCountP >= 4 )
    {
        // Unlock the exit door.
        object oDoor = GetObjectByTag("DoorOrbRoom");
        if ( GetLocked(oDoor) )
        {
            DelayCommand(fDelay, AssignCommand(oDoor, PlaySound("gui_picklockopen")));
            DelayCommand(fDelay, SetLocked(oDoor, FALSE));
        }

        // Check that each of the words have been spoken (i.e. no counts are zero).
        if ( nCountA * nCountI * nCountM * nCountP != 0 )
        {
            // We are done. Destroy ourself.
            SetLocalInt(oSelf, "SELF_DESTRUCT_INITIATED", TRUE);
            DestroyObject(oSelf, fLongDelay + 0.5); // Enough time for all the delayed commands to finish.

            // Also destroy the orb.
            object oOrb = GetNearestObjectByTag("OrbWhite");
            DestroyObject(oOrb, fLongDelay);
            // Check if each word was spoken exactly once (i.e. all counts are one).
            if ( nCountA * nCountI * nCountM * nCountP == 1 )
            {
                // Create a crystal ball.
                DelayCommand(fLongDelay, CreateItemVoid("crystalball",
                                                        GetWaypointByTag("WP_CrystalBall")));
                // Snazzier special effects.
                DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectVisualEffect(VFX_IMP_DISPEL_DISJUNCTION), oOrb));
            }
            else
                // Snazzy special effects.
                DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectVisualEffect(VFX_IMP_DISPEL), oOrb));
        }//if ( all four words spoken )
    }//if ( four words spoken )
}//DoReward()

