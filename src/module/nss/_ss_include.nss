#include "_mod_include"

//void main() { }

const int DISABLE_ALL_SPAWNS = FALSE;
const int SP_START = 1;
const string spBase = "spawnPoint";
const string spCount = "spawnPointCount";
const int DEFAULT_RESPAWN_TIME = 90;

// store the spawn waypoints as objects so we can iterate easily
void init(object area)
{
    object wp = GetFirstObjectInArea(area);
    int i = SP_START;
    int num = 0;
    while (GetIsObjectValid(wp))
    {
        string sTagLeft = GetStringLeft(GetTag(wp),5);
        if (sTagLeft=="SPAWN")
        {
            string var = spBase + IntToString(i);
            SetLocalObject(area, var, wp);
            i++;
            num++;
        }
        wp = GetNextObjectInArea(area);
    }
    if (num > 0)
        SetLocalInt(area, spCount, num);
    else
        SetLocalInt(area, spCount, -1);
}

int GetNumSpawnPoints(object area)
{
    int num = GetLocalInt(area, spCount);
    if (num == 0)
        init(area);
    num = GetLocalInt(area, spCount);
    if (num == -1)
        return 0;
    return num;
}

object GetSpawnPoint(object area, int i)
{
    return GetLocalObject(area, spBase + IntToString(i));
}

string GetSpawnTag(object wp, int i)
{
    string newTag = GetLocalString(wp, "NewTag");
    if (newTag == "")
        newTag = "spawn" + IntToString(i);
    return newTag;
}

// store the encounters so we can iterate easily
void initEnc(object area)
{
    object obj = GetFirstObjectInArea(area);
    int i = 1;
    int num = 0;
    object enc = GetNearestObject(OBJECT_TYPE_ENCOUNTER, obj, i);
    while (GetIsObjectValid(enc))
    {
        string var = "encounter" + IntToString(i);
        SetLocalObject(area, var, enc);
        SetLocalInt(enc, "EncounterIndex", i);
        num++;
        i++;
        enc = GetNearestObject(OBJECT_TYPE_ENCOUNTER, obj, i);
    }
    if (num > 0)
        SetLocalInt(area, "NumEncounters", num);
    else
        SetLocalInt(area, "NumEncounters", -1);
}

int GetNumEncounters(object area)
{
    int num = GetLocalInt(area, "NumEncounters");
    if (num == 0)
        initEnc(area);
    num = GetLocalInt(area, "NumEncounters");
    if (num == -1)
        return 0;
    return num;
}

object GetEncounter(object area, int i)
{
    return GetLocalObject(area, "encounter" + IntToString(i));
}

// Return the area's respawn time, in in-game hours
int GetRespawnTime(object area)
{
    int RespawnTime = GetLocalInt(area, "RESPAWN_TIME");
    if ( RespawnTime == 0 )
        RespawnTime = DEFAULT_RESPAWN_TIME;
    return RespawnTime;
}

