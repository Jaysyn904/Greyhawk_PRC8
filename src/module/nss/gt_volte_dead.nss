// "Text Appears When" Volte is not ready to spawn.

#include "_ss_include"

// Check if the attack at the given waypoint tag is ready to go. That means there
// aren't already PCs there and all the nearby encounters are active. If there are
// no encounters in the area, it does not check that encounters are active.
int CheckAttackReady(string sWP);

// Copied from _ss_area_spawn.nss so we can check for SS spawns.
// evaluate spawn rate and return TRUE if thing should spawn
int EvalSpawnRate(object wp, int respawnFactor);

int StartingConditional()
{
    int bVolteExists, bVolteReadyToSpawn;

    bVolteExists = GetIsObjectValid(GetObjectByTag("bl_volte"));
    if (bVolteExists)
        return FALSE;
    bVolteReadyToSpawn = CheckAttackReady("SPAWN_bl_volte");
    if (bVolteReadyToSpawn)
        return FALSE;
    return TRUE;
}


// Check if the Sparky Spawns at the area of the given waypoint tag are ready to go.
int CheckAttackReady(string sWP)
{
    object oWP = GetWaypointByTag(sWP);
    int bReady = 1, nEvalSpawnRate, nNumSpawnPoints, nObj;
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
    return bReady;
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

