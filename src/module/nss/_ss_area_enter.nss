#include "_ss_include"
#include "_kmb_inc"

const float DEF_DELAY = 300.0;  // 5 min
const float MIN_DELAY = 30.0;

void DoAreaCleanup(object area);
void DoAreaInit(object area, object pc);

void main()
{
    object area = OBJECT_SELF;
    object pc = GetEnteringObject();
    if ( !GetCausesSpawn(pc) )
        return;

    if (dbg) PrintString("[_ss_area_enter] " + GetName(area) + " START");

    if (GetLocalInt(area, "ShowMap")) {
        ExploreAreaForPlayer(area, pc, TRUE);
        }
    // the following adapted from anewonenter, formerly kmb_area_enter
    else  { // no need to do this if the map is always explored above
        int nMapRegion = GetMapRegion(area);
        // If there is no MapRegion defined for the area, stop here
        if ( nMapRegion != 0 )
            {
            // Does the area get auto-hidden each entry?
            if ( nMapRegion < 0 )
                ExploreAreaForPlayer(area, pc, FALSE);
            // Should the area be auto-explored?
            else if ( GetPlayerHasMap(pc, nMapRegion) )
                ExploreAreaForPlayer(area, pc, TRUE);
            // END killer map books
            }
        }

    int areaSpawnDisabled = GetLocalInt(area, "SpawnDisabled");
    if (areaSpawnDisabled)
    {
        if (dbg) PrintString("[_ss_area_enter] area " + GetName(area) + " areaSpawnDisabled");
        return;
    }

    // from here on, only exec once
    if ( !AcquireMutex(area) )
    {
        if (dbg) PrintString("[_ss_area_enter] area " + GetName(area) + " AcquireMutex is FALSE");
        return;
    }

    DoAreaInit(area, pc);
}

void DelayedCleaner(object area, float delay)
{
    if (dbg) PrintString("[_ss_area_enter.DelayedCleaner] area " + GetName(area) + " START");
    if ( GetLocalInt(area, "CUSTOM_SPAWNS") )
    {
        if (dbg) PrintString("[_ss_area_enter.DelayedCleaner] area " + GetName(area) + " has CUSTOM_SPAWNS set, going back to sleep");
        DelayCommand(delay, DelayedCleaner(area, delay));
        return;
    }
    if ( GetAreaContainsPC(area) )
    {
        if (dbg) PrintString("[_ss_area_enter.DelayedCleaner] area " + GetName(area) + " occupied, going back to sleep");
        DelayCommand(delay, DelayedCleaner(area, delay));
        return;
    }

    if (dbg) PrintString("[_ss_area_enter.DelayedCleaner] area " + GetName(area) + " unoccupied, calling DoAreaCleanup");
    DoAreaCleanup(area);

    // last thing: release mutex
    ReleaseMutex(area);
}

void DoAreaInit(object area, object pc)
{
    // compute and store average level of PCs in the party
    SetLocalInt(area, "PARTY_LEVEL", GetAverageLevel(pc));
    SetLocalInt(area, "PARTY_SIZE", GetNumPC(pc));

    ExecuteScript("_ss_area_spawns", area);

    string initScript = GetLocalString(area, "InitScript");
    if (initScript != "")
    {
        if (dbg) PrintString("[_ss_area_enter] InitScript: " + initScript);
        int delay = GetLocalInt(area, "InitDelay");
        if (delay == 0)
            ExecuteScript(initScript, area);
        else if (delay > 0)
            DelayCommand(IntToFloat(delay), ExecuteScript(initScript, area));
        // negative value disables
     }

     // setup a delayed execution of the area cleaner since area exit does not fire
     // due to the last PC logging out
     float delay = GetLocalFloat(area, "CLEAN_DELAY");
     if (delay <= 0.0)
        delay = DEF_DELAY;
     else if (delay <= MIN_DELAY)
        delay = MIN_DELAY;
     if (dbg) PrintString("[_ss_area_enter] area " + GetName(area) + " starting DelayedCleaner at " + FloatToString(delay));
     DelayCommand(delay, DelayedCleaner(area, delay));
}

// check mutex and execute area cleanup
void DoAreaCleanup(object area)
{
    ExecuteScript("_ss_area_clean", area);

    string cleanup = GetLocalString(area, "CleanupScript");
    if ( GetStringLength(cleanup) > 0 )
    {
        int delay = GetLocalInt(area, "CleanupDelay");
        if (delay == 0)
            ExecuteScript(cleanup, area);
        else if (delay > 0)
            DelayCommand(IntToFloat(delay), ExecuteScript(cleanup, area));
        // negative disables
    }
}

