
const int dbg = FALSE;

//void main() { }

// only one caller can get the TRUE value, all subsequent callers
// get FALSE -- until someone calls ReleaseMutex(sameObject)
int AcquireMutex(object area)
{
    int ret = GetLocalInt(area, "MUTEX");
    if (ret)
        return FALSE;
    SetLocalInt(area, "MUTEX", TRUE);
    return TRUE;
}
// sets the value of the object's mutex to FALSE
void ReleaseMutex(object area)
{
    SetLocalInt(area, "MUTEX", FALSE);
}
// returns the current value of the object's mutex
int GetMutex(object area)
{
    return GetLocalInt(area, "MUTEX");
}

// check if this creature should cause spawns
int GetCausesSpawn(object creature)
{
    // player only
    if ( GetIsPC(creature) && !GetIsDM(creature) && !GetIsDMPossessed(creature) )
        return TRUE;
    return FALSE;
}

// set plot flag false, set destroyable true, destroy
void ForceDestroyObject(object thing, float delay=2.0f)
{
    if (dbg) PrintString("[_mod_include.ForceDestroyObject] " + GetTag(thing) + " " + GetResRef(thing));
    SetPlotFlag(thing, FALSE);
    AssignCommand(thing, SetIsDestroyable(TRUE));
    DelayCommand(delay, DestroyObject(thing));
}

// get the minimum xp needed for the specified level (hit dice)
int GetMinXP(int level)
{
    return ((level * (level - 1)) / 2) * 1000;
}

// returns the number of game hours since start of the calendar
// these are large values but differences are still useful
int GetAbsoluteHour()
{
    int ret = GetCalendarYear();
    ret = 12*ret + GetCalendarMonth();
    ret = 28*ret + GetCalendarDay();
    ret = 24*ret + GetTimeHour();
    return ret;
}

// get the current time in seconds
int GetTime()
{
    int ret = FloatToInt(HoursToSeconds(GetAbsoluteHour()));
    ret = ret + 60*GetTimeMinute();
    ret = ret + GetTimeSecond();
    return ret;
}

// get average level of PCs in the same party as specified pc
int GetAverageLevel(object pc)
{
    int n = 0;
    int hd = 0;
    object obj = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(obj) )
    {
        hd += GetHitDice(obj);
        n++;
        obj = GetNextFactionMember(pc, TRUE);
    }
    if (n == 0)
        return 0; // DM caused the spawn, no scaling
    float fhd = IntToFloat(hd);
    float fn = IntToFloat(n);

    float f = fhd/fn;
    int a = hd/n;
    if (IntToFloat(a) < f)
        return a+1;
    return a;
}

// gets the number of enemies of the specified PC (or an arbitrary
// PC) in the area
int GetNumEnemy(object oArea, object oPC=OBJECT_INVALID)
{
    int ret = 0;
    object pc = oPC;
    if (pc == OBJECT_INVALID)
        pc = GetFirstPC();
    object obj = GetFirstObjectInArea(oArea);
    while( GetIsObjectValid(obj) )
    {
        if ( GetObjectType(obj) == OBJECT_TYPE_CREATURE && GetIsEnemy(obj, pc)
            && !GetIsDead(obj) )
            ret++;
        obj = GetNextObjectInArea(oArea);
    }
    return ret;
}
// get the number of PCs in the specified PC's party, optionally
// in the specified area
int GetNumPC(object leader, object oArea=OBJECT_INVALID)
{
    int ret = 0;
    object pc = GetFirstFactionMember(leader, TRUE);
    while ( GetIsObjectValid(pc) && GetIsPC(pc)
        && !GetIsDM(pc) && !GetIsDMPossessed(pc)
        && !GetIsObjectValid(GetMaster(pc)) )
    {
        if ( !GetIsObjectValid(oArea) || oArea == GetArea(pc) )
            ret++;
        pc = GetNextFactionMember(leader, TRUE);
    }
    return ret;
}
object GetRandomPC(object leader, object oArea=OBJECT_INVALID)
{
    int num = GetNumPC(leader, oArea);
    int n = Random(num);
    int i = 0;
    object ret = GetFirstFactionMember(leader, TRUE);
    while ( GetIsObjectValid(ret) && GetIsPC(ret)
        && !GetIsDM(ret) && !GetIsDMPossessed(ret)
        && !GetIsObjectValid(GetMaster(ret)) )
    {
        if ( !GetIsObjectValid(oArea) || oArea == GetArea(ret) )
        {
            if (i == n)
                return ret;
        }
        i++;
        ret = GetNextFactionMember(leader, TRUE);
    }
    // this shouldn't happen (unless a PC drops out during loop - possible?)
    // but default to leader in that case
    return leader;
}

// PC and not DM; getIsPC() returns true for all Player-Controlled objects
int GetIsPlayer(object creature)
{
    return GetIsPC(creature) && !GetIsDM(creature) && !GetIsDMPossessed(creature);
}

int GetAreaContainsPC(object oArea)
{
    object obj = GetFirstObjectInArea(oArea);
    while ( GetIsObjectValid(obj) )
    {
        if ( GetIsPlayer(obj) )
            return TRUE;
        obj = GetNextObjectInArea(oArea);
    }
    return FALSE;
}

int GetAreaContainsEnemy(object area, object pc=OBJECT_INVALID)
{
    return GetNumEnemy(area, pc);
}

