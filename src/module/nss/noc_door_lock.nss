// relock door
// not for doors managed by area init script
void main()
{
    object door = OBJECT_SELF;
    float dt = GetLocalFloat(door, "TIME_TO_CLOSE");
    if (dt <= 0.0)
        dt = GetLocalFloat(door, "TimeToClose"); // inconsistent use :-(
    if (dt <= 0.0)
        dt = 120.0;

    string keyTag = GetLockKeyTag(door);
    //PrintString("[noc_door_close] keyTag = " + keyTag);
    if  ( keyTag != "" )  // door that requires a special key
    {
        //PrintString("[noc_door_close] relocking " + GetName(door) + " in " + FloatToString(dt));
        AssignCommand(door, DelayCommand(dt, ActionCloseDoor(door)));
        dt += 2.0;
        AssignCommand(door, DelayCommand(dt, SetLocked(door, TRUE)));
    }
}
