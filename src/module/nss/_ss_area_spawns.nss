// _ss_area_spawns.nss

#include "NW_I0_GENERIC"
#include "_ss_include"

const int localDebug = TRUE;

string GetSpawnResref(object wp, int level);

void testSpawnScaler(object wp, int lev1, int lev2)
{
    int level = lev1;
    while (level <= lev2)
    {
        string rr = GetSpawnResref(wp, level);
        level++;
    }
}

string GetSpawnResref(object wp, int level)
{
    int offset = 0;
    int step = GetLocalInt(wp, "ScaleStep");
    int base = GetLocalInt(wp, "ScaleBase");

    if ( step && level) // step==0 if not set, level==0 if DM caused spawns
    {
        // scaled to level: get offset 1 up to base, then shifts up
        int num = level - base + step - 1; // div below truncates
        if (num < 0)
            num = 0;
        offset = 1 + num / step; // truncates
        if (dbg || localDebug) PrintString("[_ss_area_spawns] base="+IntToString(base) + " step="+IntToString(step) + " level = " + IntToString(level) + " -> offset = " + IntToString(offset));
    }

    if (offset > 0)
    {
        // pick from scale list, work down until we find a resref value
        while (offset > 0)
        {
            string var = "Creature_"+IntToString(offset);
            string rr = GetLocalString(wp, var);
            if (rr != "")
                return rr;
            offset--;
        }
    }

    // Random Monster Off of List
    int iTable = GetLocalInt(wp, "NumCreatures");
    if (iTable > 0)
    {
        int iTableRoll = 1; // default
        if (iTable > 1) // random encounter
        {
            // check previous roll
            iTableRoll = GetLocalInt(wp, "LastTableRoll");
            if (iTableRoll == 0) // never checked or slain (_ss_area_clean)
            {
                iTableRoll = Random(iTable)+1;
                SetLocalInt(wp, "LastTableRoll", iTableRoll);
                SetLocalInt(wp, "LastSpawnRate", GetLocalInt(wp, "SpawnRate"));
                SetLocalInt(wp, "SpawnRate", 100);
            }
        }
        string rr = GetLocalString(wp, "Creature_"+IntToString(iTableRoll));
        if (rr != "")
            return rr;
    }
    return "nw_badger";
}

// evaluate spawn rate and return TRUE if thing should spawn
int EvalSpawnRate(object wp, int respawnFactor)
{
    int NightOnly = GetLocalInt(wp, "NightOnly");
    if (NightOnly && !GetIsNight())
        return FALSE;
    int DayOnly = GetLocalInt(wp, "DayOnly");
    if (DayOnly && !GetIsDay())
        return FALSE;

    int sRate = GetLocalInt(wp, "SpawnRate");

    int lastDeath = GetLocalInt(wp, "LastDeath");
    int dt = GetAbsoluteHour() - lastDeath;
    int RespawnTime = GetRespawnTime(GetArea(wp));
    if (dbg || localDebug) PrintString("[_ss_area_spawns] EvalSpawnRate: sRate = "
        + IntToString(sRate) + " dt = " + IntToString(dt) + " factor = " + IntToString(respawnFactor));
    if (sRate == 100) // fixed encounter
    {
        if (dt < RespawnTime)
        {
            if (dbg || localDebug) PrintString("[_ss_area_spawns] EvalSpawnRate: sRate == 100 && dt < "
                + IntToString(RespawnTime));
            return FALSE;
        }
        return TRUE;
    }
    // typically respawnFactor is 1, mobs respawn gradually over next few hours real time
    if (dt < sRate*respawnFactor/2)
    {
        if (dbg&&localDebug) PrintString("[_ss_area_spawns] EvalSpawnRate: dt < sRate*respawnFactor/2");
        return FALSE; // no respawn for first half of time
    }
    if (dt < sRate*respawnFactor)
    {
        if (dbg || localDebug) PrintString("[_ss_area_spawns] EvalSpawnRate: dt < sRate*respawnFactor");
        return (d100() < dt);
    }
    return (d100() < sRate);
}

int EvalScaleNum(object wp, int num)
{
    return FALSE; // disabled for now

    // scale numbers of mobs if more than 3 PCs
    int sRate = GetLocalInt(wp, "SpawnRate");
    int n = num - 3;
    if (n <= 0 || sRate == 100)
        return FALSE;
    n = n * sRate/4;
    if (dbg || localDebug) PrintString(
        "[_ss_area_spawns] EvalScaleNum: num=" + IntToString(num)
        + " sRate=" + IntToString(sRate)
        + " chance=" + IntToString(n));
    return (d100() < n);
}

void SetFaction(object wp, object creature)
{
    string sFactionS = GetLocalString(wp, "SpawnFaction");
    if (dbg || localDebug) PrintString("[_ss_area_spawns.SetFaction] " + sFactionS);

    if (sFactionS == "")
        ChangeToStandardFaction(creature, STANDARD_FACTION_HOSTILE);
    else
    {
        if (sFactionS != "DEFAULT")
        {
            int iNewFaction = STANDARD_FACTION_HOSTILE;
            if (sFactionS == "COMMONER")
            {
                if (dbg) PrintString("[_ss_area_spawn.SetFaction] COMMONER");
                iNewFaction = STANDARD_FACTION_COMMONER;
            }
            else if (sFactionS == "DEFENDER")
            {
                if (dbg) PrintString("[_ss_area_spawn.SetFaction] DEFENDER");
                iNewFaction = STANDARD_FACTION_DEFENDER;
            }
            else if (sFactionS == "HOSTILE")
            {
                if (dbg) PrintString("[_ss_area_spawn.SetFaction] HOSTILE");
                iNewFaction = STANDARD_FACTION_HOSTILE;
            }
            else if (sFactionS == "MERCHANT")
            {
                if (dbg) PrintString("[_ss_area_spawn.SetFaction] MERCHANT");
                iNewFaction = STANDARD_FACTION_MERCHANT;
            }
            ChangeToStandardFaction(creature, iNewFaction);
        }
    }
}

void doSpawn(object area, object wp, int i, int numPC, int avgLevel, int respawnFactor)
{
    string spawnTag = GetSpawnTag(wp, i);
    string newName = GetLocalString(wp, "NewName");
    int doit = TRUE;
    int isPlaceable = GetLocalInt(wp, "SpawnPlaceable");
    int isCreature = !isPlaceable;

    object target;
    int objectType = OBJECT_TYPE_CREATURE;
    if (isPlaceable)
        objectType = OBJECT_TYPE_PLACEABLE;

    // if WalkPatrol is true, there is a patrol of creatures with duplicate TAGs
    if ( !GetLocalInt(wp, "WalkPatrol") )
    {
        // check if exists (since placeables are not always cleaned)
        target = GetNearestObjectByTag(spawnTag, wp);
        if ( GetIsObjectValid(target) )
        {
            string resref = GetResRef(target);
            if (isCreature)
            {
                if (GetIsDead(target))
                    if (dbg || localDebug) PrintString("[_ss_area_spawns]   spawn " + GetTag(target) + "," + GetResRef(target) + " blocked - DEAD, skipping");
                else
                    if (dbg || localDebug) PrintString("[_ss_area_spawns]   spawn " + GetTag(target) + "," + GetResRef(target) + " blocked - ALIVE, skipping");
            }
            else
                if (dbg || localDebug) PrintString("[_ss_area_spawns]   spawn " + GetTag(target) + "," + GetResRef(target) + " blocked - placeable EXISTS, skipping");
            return;
        }
    }

    if ( !EvalSpawnRate(wp, respawnFactor) )
    {
        if (dbg || localDebug) PrintString("[_ss_area_spawns] no random spawn");
        return;
    }

    string resref = GetStringLowerCase(GetSpawnResref(wp, avgLevel));

    target = CreateObject(objectType, resref, GetLocation(wp), FALSE, spawnTag);

    if ( GetIsObjectValid(target) )
    {
        if (dbg || localDebug) PrintString("[_ss_area_spawns] create " + GetResRef(target) + " with tag " + GetTag(target) + " OK");
        SetFaction(wp, target);
        if (newName != "")
            SetName(target, newName);

        int iWalkWayPoints = GetLocalInt(wp, "WalkWayPoints");
        if (isCreature)
        {
            if (iWalkWayPoints == 0)
                AssignCommand(target, ActionRandomWalk());
            else if (iWalkWayPoints == 1)
                AssignCommand(target, WalkWayPoints(FALSE, 3.0));
            // else: nothing
        }
        else
        {
            SetLocalInt(target, "MAX_LEVEL", GetLocalInt(wp, "MAX_LEVEL"));
            SetLocalInt(target, "_SS_LIFECYCLE", TRUE);
        }

        string customScript = GetLocalString(wp, "CustomScript");
        if (customScript != "")
            ExecuteScript(customScript, target);

        SetLocalInt(wp, "WasSpawned", TRUE);

        // possibly make another identical creature
        if ( isCreature )
        {
            int extras = 0;
            if ( GetLocalInt(wp, "ScaleNumSpawn") )
            {
                int cr = FloatToInt( GetChallengeRating(target) );
                int pcr = numPC * avgLevel;
                while ( (1+extras)*cr < pcr )
                    extras++;
            }
            else if ( EvalScaleNum(wp, numPC) )
                extras = 1;

            int n;
            for (n=0; n<extras; n++)
            {
                location loc = GetRandomLocation(area, wp, 3.0f);
                target = CreateObject(OBJECT_TYPE_CREATURE, resref, loc, FALSE, "ex"+spawnTag);
                if ( GetIsObjectValid(target))
                {
                    SetFaction(wp, target);
                    AssignCommand(target, ActionRandomWalk());
                    if (dbg || localDebug) PrintString("[_ss_area_spawns] create extra " + GetResRef(target) + " with tag " + GetTag(target) + " OK");
                }
            }
        }

    }
    else
        PrintString("[_ss_area_spawns] create: resref = " + resref + " FAILED");
}

void main()
{
    if (DISABLE_ALL_SPAWNS)
        return;
    object area = OBJECT_SELF;

    PrintString("[_ss_area_spawns] spawning " + GetName(area));
    object pc = GetEnteringObject();

    int respawnFactor = GetLocalInt(area, "RespawnFactor");
    if (respawnFactor == 0)
        respawnFactor = 1;
    int numPC = GetLocalInt(area, "PARTY_SIZE");
    int avgLevel = GetLocalInt(area, "PARTY_LEVEL");
    PrintString("[_ss_area_spawns] party size: " + IntToString(numPC) + " average level: " + IntToString(avgLevel));

    int num = GetNumSpawnPoints(area);
    int i = SP_START;
    while (i <= num)
    {
        object wp = GetSpawnPoint(area, i);
        if (dbg) PrintString("[_ss_area_spawns] SpawnPoint " + IntToString(i) + " tag is " + GetTag(wp));
        if ( GetIsObjectValid(wp) )
        {
            doSpawn(area, wp, i, numPC, avgLevel, respawnFactor);
            //testSpawnScaler(wp, 1, 40);
        }
        i++;
    }
}


