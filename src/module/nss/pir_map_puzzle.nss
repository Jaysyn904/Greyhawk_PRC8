
// TODO: move this to a suitable place
const int MAP_FOLLOW_REWARD = 250;
void doPuzzleReward(object pc, object map)
{
    if ( !GetLocalInt(map, "XP_REWARD") )
    {
        object pm = GetFirstFactionMember(pc, TRUE);
        while (GetIsObjectValid(pm))
        {
            GiveXPToCreature(pm, MAP_FOLLOW_REWARD);
            pm = GetNextFactionMember(pc, TRUE);
        }
    }
    SetLocalInt(map, "XP_REWARD", TRUE);
}


void main()
{
    object trig = OBJECT_SELF;
    int mp = GetLocalInt(trig, "MapPoint");
    object pc = GetEnteringObject();
    // check which map the PC has
    object map;
    map = GetItemPossessedBy(pc,"pir_jackmap1");
    if (!GetIsObjectValid(map))
        map = GetItemPossessedBy(pc,"pir_jackmap2");
    if (!GetIsObjectValid(map))
        map = GetItemPossessedBy(pc,"pir_jackmap3");
    if (!GetIsObjectValid(map))
        return;

    int path = GetLocalInt(map, "MapPath");
    int cur = GetLocalInt(map, "MapPoint");
    string expected = "pir_mt_start";
    if (cur > 0)
        expected = "pir_mt_" + IntToString(path) + IntToString(cur+1);

    string actual = GetTag(trig);

    if (expected == actual) // start or on path
    {
        if ( GetLocalInt(trig, "LastTrigger") )
        {
            object wploc = GetNearestObjectByTag("WP_PIT", pc);
            if ( !GetIsObjectValid(wploc) )
                SendMessageToPC(pc, "BUG: Failed to find expected location marker - please report.");

            // create WP where rope can be deployed
            object wp = CreateObject(OBJECT_TYPE_WAYPOINT, "pir_watery_pit", GetLocation(wploc));
            SetLocalInt(wp, "AreaClean", TRUE);

            if ( !GetIsObjectValid(wp) )
                SendMessageToPC(pc, "BUG: Failed to create final waypoint for rope use - please report.");

            FloatingTextStringOnCreature("This must be it, but we are going to need some rope!", pc, TRUE);
            doPuzzleReward(pc, map);
            // destroy the map to avoid various complicated exploits
            // it is kind of like using a key when you open a lock
            DestroyObject(map, 2.0f);
            DelayCommand(2.0f, FloatingTextStringOnCreature("The map falls to pieces and is blown away in the wind.", pc, TRUE));
        }
        else
            SetLocalInt(map, "MapPoint", cur+1);
    }
    else // lost
        DeleteLocalInt(map, "MapPoint"); //==0: have to start over
    PrintString("[pir_map_puzzle] expected: " + expected + " actual: " + actual
        + " --> MapPoint: " + IntToString(GetLocalInt(map, "MapPoint")));
}



