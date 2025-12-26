#include "_mod_include"

void initGlobes()
{
    if (dbg) PrintString("[wpm_p1a_init] initGlobes");
    string tag = "wpm_globe";

    int n;
    // check if all globes spawned
    int num = 0;
    for (n=1; n<=8; n++)
    {
        string s = tag + IntToString(n);
        object globe = GetObjectByTag(s);
        if ( GetIsObjectValid(globe) )
        {
            if (dbg) PrintString("[wpm_p1a_init] initGlobes: found " + s);
            num++;
        }
        else
            if (dbg) PrintString("[wpm_p1a_init] initGlobes: FAILED to find " + s);
    }
    if (num == 8)
    {
        // all globes present, pick key location
        int loc = d8();
        if (dbg) PrintString("[wpm_p1a_init] initGlobes: putting key into globe " + IntToString(loc));
        for (n=1; n<=8; n++)
        {
            string s = tag + IntToString(n);
            object globe = GetObjectByTag(s);
            if (n == loc)
            {
                SetLocalInt(globe, "HasKey", 1);
            }
            else
                SetLocalInt(globe, "HasKey", 0);

            // clear previous spawn setup, if any
            object wp = GetNearestObjectByTag("SPAWN_globe", globe);
            SetLocalInt(wp, "SPAWN_VALUE", 0);
        }

        // preselect spawns so each appears at least once
        for (n=1; n<=6; n++)
        {
            int done = FALSE;
            while (!done)
            {
                int g = d8();
                string s = tag + IntToString(g);
                object globe = GetObjectByTag(s);
                object wp = GetNearestObjectByTag("SPAWN_globe", globe);
                int sv = GetLocalInt(wp, "SPAWN_VALUE");
                if (sv == 0)
                {
                    if (dbg) PrintString("[wpm_p1a_init] initGlobes: preseting globe "
                        + IntToString(g) + " with SPAWN_VALUE " + IntToString(n));
                    SetLocalInt(wp, "SPAWN_VALUE", n);
                    done = TRUE;
                }
                else if (dbg)
                    if (dbg) PrintString("[wpm_p1a_init] initGlobes: globe "
                        + IntToString(g) + " already preset, trying another...");
            }
        }

        // close and lock door
        if (dbg) PrintString("[wpm_p1a_init] initDoors: close/lock WPM_GlobeDoor");
        object door = GetObjectByTag("WPM_GlobeDoor");
        ActionCloseDoor(door);
        ActionLockObject(door);
    }
}

void initGolemDoor()
{
    object golem = GetObjectByTag("wpm_golem3");
    if ( GetIsObjectValid(golem) )
    {
        if (dbg) PrintString("[wpm_p1a_init] initDoors: close/lock WPM_GlobeDoor");
        object door = GetObjectByTag("WPM_GolemDoor");
        ActionCloseDoor(door);
        ActionLockObject(door);
    }
}

void main()
{
    initGlobes();
    initGolemDoor();
}
