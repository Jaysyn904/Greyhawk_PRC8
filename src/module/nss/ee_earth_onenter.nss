// OnEnter script for the trigger that monitors PCs entering and attempting to
// leave the Temple of Elemental Earth Evil.


#include "ee_earth_inc"


// The tag of the trigger(s) that define accepted paths to the center of the room.
const string PATH_TAG = "EE_EarthPathToPyramid";

// Resets oSpawnSpot so that a new elemental guardian can spawn, but only if
// oSpawn is the most recent sawn from it.
// (The "only if" clause should imply that oSpawn was killed rather than despawned.)
void ResetSpawn(object oSpawnSpot, object oSpawn);


void main()
{
    object oSelf    = OBJECT_SELF;
    object oEnterer = GetEnteringObject();
    int bPatrol = !GetIsEarthFriend(oEnterer);
    int nCount; // Used by various loops to count iterations.

    // Only fire for PCs.
    if ( !GetIsPC(oEnterer) )
        return;

    // Special check to better handle a log out/in.
    // Make sure the enterer is already on the path to the pyramid.
    nCount = 1;
    object oPath = GetNearestObjectByTag(PATH_TAG, oEnterer, 1);
    // Loop through all paths, stopping if oEnterer is in one of them.
    while ( oPath != OBJECT_INVALID  && bPatrol )
        if ( GetIsInSubArea(oEnterer, oPath) )
            bPatrol = FALSE;
        else
            oPath = GetNearestObjectByTag(PATH_TAG, oEnterer, ++nCount);

    // Spawn the earth elementals if they are buried.
    nCount = 0;
    while ( nCount++ < NUM_SENTRIES )
    {
        string sCount = IntToString(nCount);
        object oSpawnSpot = GetNearestObjectByTag("EE_EarthSpawn" + sCount, oSelf);

        // If this local variable is OBJECT_INVALID, then the elemental is buried (so can spawn).
        // If this local variable is a different invalid object, then the elemental is dead (so cannot spawn).
        // If this local variable is a valid object, then the elemental is already spawned.
        if ( oSpawnSpot != OBJECT_INVALID  &&
             GetLocalObject(oSpawnSpot, LV_ELEMENTAL) == OBJECT_INVALID )
        {
            location lSpawn = GetLocation(oSpawnSpot);

            // Create an earth elemental.
            object   oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ee_earth", lSpawn,
                                           TRUE, EARTH_TAG_BASE + sCount);
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(1772), lSpawn); // CEPVFX_AOE_WALL_DUST
            DelayCommand(0.5 + Random(20)/20.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                    EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), lSpawn));

            // Link elemental and spawn spot.
            SetLocalObject(oSpawnSpot, LV_ELEMENTAL, oSpawn);
            SetLocalObject(oSpawn, LV_ORIGIN, oSpawnSpot);

            // Schedule a reset.
            DelayCommand(TurnsToSeconds(EARTH_RESPAWN_TIME), ResetSpawn(oSpawnSpot, oSpawn));

            // Initiate a patrol, if appropriate.
            if ( bPatrol )
                // Delayed so that the appear animation can complete first.
                DelayCommand(6.0, SignalEvent(oSpawn, EventUserDefined(EVENT_PATROL)));
        }
    }
}


// Resets oSpawnSpot so that a new elemental guardian can spawn, but only if
// oSpawn is the most recent sawn from it.
// (The "only if" clause should imply that oSpawn was killed rather than despawned.)
void ResetSpawn(object oSpawnSpot, object oSpawn)
{
    // Make sure oSpawn is still the latest spawn.
    if ( GetLocalObject(oSpawnSpot, LV_ELEMENTAL) == oSpawn )
    {
        // Safety check -- is oSpawn still around? (Odd, but possible.)
        if ( GetIsObjectValid(oSpawn)  &&  !GetIsDead(oSpawn) )
            DelayCommand(TurnsToSeconds(EARTH_RESPAWN_TIME), ResetSpawn(oSpawnSpot, oSpawn));
        else
            // Clear the local so the elemental can spawn again.
            DeleteLocalObject(oSpawnSpot, LV_ELEMENTAL);
    }
}

