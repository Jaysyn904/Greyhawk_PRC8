void main()
{
    object hgc = GetObjectByTag("hgc_nosnra");
    if ( GetIsObjectValid(hgc) )  // chief is alive: lock doors
    {
        //PrintString("[hgc_upper_init] initDoors: close/lock doors");
        object door = GetObjectByTag("hgc_caverndoor");
        float t2c = GetLocalFloat(door, "TimeToClose");
        SetLocalFloat(door, "TimeToClose", 2.0f);
        ExecuteScript("noc_door_close", door);
        ExecuteScript("noc_door_lock", door);
        DelayCommand(5.0, SetLocalFloat(door, "TimeToClose", t2c)); // reset

        door = GetObjectByTag("hgc_chamberdoor");
        t2c = GetLocalFloat(door, "TimeToClose");
        SetLocalFloat(door, "TimeToClose", 2.0f);
        ExecuteScript("noc_door_close", door);
        ExecuteScript("noc_door_lock", door);
        ExecuteScript("noc_door_trap", door);
        DelayCommand(5.0, SetLocalFloat(door, "TimeToClose", t2c)); // reset
    }
}
