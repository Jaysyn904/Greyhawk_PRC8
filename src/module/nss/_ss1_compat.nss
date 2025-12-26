
#include "_ss_include"

int GetVersion(object area, object eo)
{
    if (GetLocalInt(area, "SS_VERSION"))
        return TRUE;
    object v = GetNearestObjectByTag("SS_VERSION", eo);
    if (GetIsObjectValid(v))
    {
        SetLocalInt(area, "SS_VERSION", TRUE);
        return TRUE;
    }
    return FALSE;
}

// rewrite spawn waypoints vars to be compatible with new system
// note: uses the new SS iteration which inits properly
void main()
{
    object area = OBJECT_SELF;
    object eo = GetEnteringObject();
    if ( !GetCausesSpawn(eo) )
        return;
    // check if this area already has new span tags
    if (GetVersion(area, eo))
        return;
    // set SS_VERSION so we don't have to do this again
    SetLocalInt(area, "SS_VERSION", TRUE);

    string var0 = "ASG_Spawn_Dawn";
    string var1 = "ASG_Spawn_Day";
    string var2 = "ASG_Spawn_Dusk";
    string var3 = "ASG_Spawn_Night";
    int num = GetNumSpawnPoints(area);
    int i = SP_START;
    while (i <= num)
    {
        object wp = GetSpawnPoint(area, i);
        i++;
        int nc = GetLocalInt(wp, "ASG_Creature_Table");
        if (nc > 0) // old system
        {
            SetLocalString(wp, "SpawnFaction", GetLocalString(wp, "ASG_Spawn_Faction"));
            SetLocalString(wp, "NewTag", GetLocalString(wp, "ASG_NewTag"));
            SetLocalInt(wp, "WalkWayPoints", GetLocalInt(wp, "ASG_WalkWayPoints"));

            int r = GetLocalInt(wp, var0);
            int r1 = GetLocalInt(wp, var1);
            int r2 = GetLocalInt(wp, var2);
            int r3 = GetLocalInt(wp, var3);
            if (r1 > r)
                r = r1;
            if (r2 > r)
                r = r2;
            if (r3 > r)
                r = r3;
            if (r < 99)
                r = 72;
            if (r > 0)
            {
                if (dbg) PrintString("[_ss1_compat] ASG_Spawn_* -> SpawnRate = " + IntToString(r) + " [OK]");
                SetLocalInt(wp, "SpawnRate", r);
            }
            else
                if (dbg) PrintString("[_ss1_compat] ASG_Spawn_* -> SpawnRate [FAILED]");


            if (dbg) PrintString("[_ss1_compat] ASG_Creature_Table -> NumCreatures = " + IntToString(nc) + " [OK]");
            SetLocalInt(wp, "NumCreatures", nc);

            // copy all available resrefs
            int j=1;
            string var = "Creature_"+IntToString(j);
            string oldvar = "ASG_"+var;
            string resref = GetLocalString(wp, oldvar);
            while (resref != "")
            {
                if (dbg) PrintString("[_ss1_compat] " +oldvar + " -> " + var + " = " + resref + " [OK]");
                SetLocalString(wp, var, resref);
                // next
                j++;
                var = "Creature_"+IntToString(j);
                oldvar = "ASG_"+var;
                resref = GetLocalString(wp, oldvar);
            }
            // last one not found be defn.
            if (dbg) PrintString("[_ss1_compat] " +oldvar + " -> " + var + " [not found]");

            int scaleMod = GetLocalInt(wp, "BOH_ScaleMod");
            if (scaleMod > 0)
            {
                if (dbg) PrintString("[_ss1_compat] BOH_ScaleMod=" + IntToString(scaleMod)
                    + " -> ScaleBase,ScaleStep = 0," + IntToString(scaleMod) + " [OK]");
                SetLocalInt(wp, "ScaleBase", 0);
                SetLocalInt(wp, "ScaleStep", scaleMod);
            }
        }
    }
}
