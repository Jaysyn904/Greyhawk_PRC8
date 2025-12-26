// This is the extended sea-based travel script.  It transports the player or
// party, and also includes a random sea encounter based on a percentage.  Note
// the encounter requires to be pre-made, and the randomness is a % it will occur

// *********************************
// *****  START CONFIGURATION  *****
// *********************************

// Waypoint tag where the party wants to go.
const string sDestinationTag = "GHDocks_WP";

// Chance of diversion to other attack area en route to destination, %
const int CHANCE_OF_ATTACK = 15;

// List of waypoint tags of possible attacks.
// Separate each tag by one space. Use no extra spaces.
// Example with 4 attacks set up:
// const string sPirateAttackWPList = "PirateAttack_WP PirateAttack2_WP SahaugunAttack_WP FlyingDragonAttack_WP";
const string sPirateAttackWPList = "PirateAttack_WP NyrDyvAttack_WP NyrDyv_Wreck_WP";

// *********************************
// *****  END CONFIGURATION    *****
// *********************************

#include "x0_i0_stringlib"
#include "_ss_include"

// Check if the attack at the given waypoint tag is ready to go. That means there
// aren't already PCs there and all the nearby encounters are active. If there are
// no encounters in the area, it does not check that encounters are active.
int CheckAttackReady(string sWP);

// Given a string-delimited list of location waypoints, pick from them randomly
// until one is both in a real area and has a ready encounter with no PCs already
// in it. If none on the list qualify, return an empty string.
string PickAttackWaypointFromList(string sAttackWPList);

// trim the leading and trailing spaces from a string
string TrimString(string s);

// Copied from _ss_area_spawn.nss so we can check for SS spawns.
// evaluate spawn rate and return TRUE if thing should spawn
int EvalSpawnRate(object wp, int respawnFactor);


void main()
{
    object oPC = GetPCSpeaker();
    object oArea = GetArea(oPC);
    location lTarget, lDest;
    string sAttackWP;
    int nTotalAttacks, bLegitAttack, bReady;

    // Determine where the party will end up.
    lDest = GetLocation(GetWaypointByTag(sDestinationTag));

    // Stop if destination isn't in a valid area
    if ( ! GetIsObjectValid(GetAreaFromLocation(lDest)) ) return;

    // Check for diversion to attack
    if ( d100() > CHANCE_OF_ATTACK )
        lTarget = lDest;
    else
    {
        sAttackWP = PickAttackWaypointFromList(sPirateAttackWPList);
        if ( sAttackWP == "" )  // no attack waypoint was found and ready
            // send PCs to their intended destination
            lTarget = lDest;
        else
            lTarget = GetLocation(GetWaypointByTag(sAttackWP));
    }

    // Loop through the party members.
    object oTarget = GetFirstFactionMember(oPC, FALSE);
    while ( GetIsObjectValid(oTarget) )
    {
        // Party members are only affected if they are in the same area.
        if  ( GetArea(oTarget) == oArea )
        {
            // Track ultimate destination on PCs, for post-attack use
            SetLocalLocation(oTarget, "ShippingDestination", lDest);
            // Send this member to the destination.
            AssignCommand(oTarget, ClearAllActions());
            AssignCommand(oTarget, ActionJumpToLocation(lTarget));
        }
        oTarget = GetNextFactionMember(oPC, FALSE);
    }
}

// Check if the attack at the given waypoint tag is ready to go. That means there
// aren't already PCs there and all the nearby encounters are active. If there are
// no encounters in the area, it does not check that encounters are active.
int CheckAttackReady(string sWP)
{
    object oWP = GetWaypointByTag(sWP);
    int bReady = 1, nEvalSpawnRate, nNumSpawnPoints, nObj;
    // Check that the nearest encounter is active
    object oEnc = GetNearestObject(OBJECT_TYPE_ENCOUNTER, oWP);
    if ( GetIsObjectValid(oEnc) )
        bReady = GetEncounterActive(oEnc);
    if ( bReady )
    {   // Check that no other PCs are in the area before we enter
        nObj = 1;
        object oCreature = GetNearestObject(OBJECT_TYPE_CREATURE, oWP, nObj);
        while ( GetIsObjectValid(oCreature) && bReady )
        {
            bReady = bReady && ( !GetIsPC(oCreature) );
            nObj = nObj + 1;
            oCreature = GetNearestObject(OBJECT_TYPE_CREATURE, oWP, nObj);
        }
    }
    if ( bReady )
    {   // check for SS spawn readiness
        object oWPArea = GetArea(oWP);
        nNumSpawnPoints = GetNumSpawnPoints(oWPArea);
        if ( nNumSpawnPoints >= 1 )
        {
            object oSSSpawnPoint = GetSpawnPoint(oWPArea, SP_START);
            nEvalSpawnRate = EvalSpawnRate(oSSSpawnPoint, 1);
            bReady = bReady && nEvalSpawnRate;
        }
    }
    if ( bReady )
    {   // Check that no loot corpses are still around
        nObj = 1;
        object oPlaceable = GetNearestObject(OBJECT_TYPE_PLACEABLE, oWP, nObj);
        while ( GetIsObjectValid(oPlaceable) && bReady )
        {
            bReady = bReady && ( GetTag(oPlaceable) != "HC_NPCCorpse_Corpse" );
            nObj = nObj + 1;
            oPlaceable = GetNearestObject(OBJECT_TYPE_PLACEABLE, oWP, nObj);
        }
    }
    return bReady;
}

// Given a string-delimited list of location waypoints, pick from them randomly
// until one is both in a real area and has a ready encounter with no PCs already
// in it. If none on the list qualify, return an empty string.
string PickAttackWaypointFromList(string sAttackWPList)
    {
        int nTotalAttacks;
        string sAttackWP, sNewAttackWPList;
        int bLegitAttack = 0, bReady = 0;
        int startpos, endpos;
        location lTarget;

        sAttackWPList = TrimString(sAttackWPList); // tidy the list
        while ( ( ! bReady ) && ( GetStringLength(sAttackWPList)>0 ) )
        {
            nTotalAttacks = GetNumberTokens(sAttackWPList, " ");
            sAttackWP = GetTokenByPosition(sAttackWPList, " ", Random(nTotalAttacks));
            lTarget = GetLocation(GetWaypointByTag(sAttackWP));
            bLegitAttack = GetIsObjectValid(GetAreaFromLocation(lTarget));
            if ( ! bLegitAttack )
            {   // log error and reset to original destination
                PrintString("PickAttackWaypointFromList: Ship transport script tried invalid waypoint: "
                            + sAttackWP + ". Check WPs in sPirateAttackWPList.");
            }
            if ( bLegitAttack )
                bReady = CheckAttackReady(sAttackWP);
            if ( ! bReady )
            {
                // remove the current WP from the list and try again
                startpos = FindSubString(sAttackWPList, sAttackWP);
                endpos = startpos + GetStringLength(sAttackWP);
                sNewAttackWPList = GetStringLeft(sAttackWPList, startpos) +
                    GetStringRight(sAttackWPList, GetStringLength(sAttackWPList)-endpos);
                sAttackWPList = TrimString(sNewAttackWPList);
            }
        }
        if ( bReady )
            return sAttackWP;
        else
            return "";
    }

// trim the leading and trailing spaces from a string
string TrimString(string s)
{
    while ( GetSubString(s, 0, 1) == " " )
        s = GetStringRight(s, GetStringLength(s)-1);
    while ( GetSubString(s, GetStringLength(s)-1, 1) == " " )
        s = GetStringLeft(s, GetStringLength(s)-1);
    return s;
}

// Copied from _ss_area_spawn.nss so we can check for SS spawns.
// evaluate spawn rate and return TRUE if thing should spawn
int EvalSpawnRate(object wp, int respawnFactor)
{
    int nightOnly = GetLocalInt(wp, "NightOnly");
    if (nightOnly && !GetIsNight())
        return FALSE;

    int sRate = GetLocalInt(wp, "SpawnRate");

    int lastDeath = GetLocalInt(wp, "LastDeath");
    int dt = GetAbsoluteHour() - lastDeath;
    int RespawnTime = GetRespawnTime(GetArea(wp));
    if (sRate == 100) // fixed encounter
    {
        if (dt < RespawnTime)
        {
            return FALSE;
        }
        return TRUE;
    }
    // typically respawnFactor is 1, mobs respawn gradually over next few hours real time
    if (dt < sRate*respawnFactor/2)
    {
        return FALSE; // no respawn for first half of time
    }
    if (dt < sRate*respawnFactor)
    {
        return (d100() < dt);
    }
    return (d100() < sRate);
}

