// retrap door
void main()
{
    object door = OBJECT_SELF;
    float dt = GetLocalFloat(door, "TIME_TO_CLOSE");
    if (dt <= 0.0)
        dt = GetLocalFloat(door, "TimeToClose"); // inconsistent use :-(
    if (dt <= 0.0)
        dt = 120.0;
    dt += 4.0;

    //PrintString("[noc_door_trap] GetTrapBaseType(door) = " + IntToString(GetTrapBaseType(door)));
    int type = GetTrapBaseType(door);
    if (type > 0) // was trapped
    {
        //PrintString("[noc_door_trap] retrapping " + GetName(door) + " in " + FloatToString(dt));
        AssignCommand(door, DelayCommand(dt, ActionCloseDoor(door)));
        dt += 2.0;
        AssignCommand(door, DelayCommand(dt, SetLocked(door, TRUE)));
        dt += 2.0;
        AssignCommand(door, DelayCommand(dt, CreateTrapOnObject(type, door)));
    }
}
