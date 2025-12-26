// close door after delay
void main()
{
    object door = OBJECT_SELF;
    float dt = GetLocalFloat(door, "TIME_TO_CLOSE");
    if (dt <= 0.0)
        dt = GetLocalFloat(door, "TimeToClose"); // inconsistent use :-(
    if (dt <= 0.0)
        dt = 120.0;
    //PrintString("[noc_door_close] closing " + GetName(door) + " in " + FloatToString(dt));
    AssignCommand(door, DelayCommand(dt, ActionCloseDoor(door)));
}
