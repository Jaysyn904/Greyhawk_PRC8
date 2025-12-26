#include "wog_speed_inc"
// called from all area transitions to enable/disable boots of travel

const int APPLY = 1;
const int REMOVE = 2;
const float MIN_DELAY = 1.0;

void Doit(object pc, object dest, float delay, int todo)
{
    object cur = GetArea(pc);
    if (GetIsObjectValid(cur) && cur == dest) // PC has arrived
    {
        if (todo == REMOVE)
            RemoveBootEffect(pc, FALSE, delay);
        else
            ApplyBootEffect(pc, FALSE, delay);
        return;
    }
    PrintString("[wog_check_boots] sleeping for " + FloatToString(delay) + " before re-check");
    DelayCommand(delay, Doit(pc, dest, delay, todo));
}

void main()
{
    object pc = OBJECT_SELF;
    if ( !GetBootsOfTravelEquipped(pc) )
        return;

    object src = GetLocalObject(pc, "SourceArea");
    object dest = GetLocalObject(pc, "DestinationArea");

    float delay = GetLocalFloat(GetModule(), "BOOT_TRANS_DELAY");
    if (delay < MIN_DELAY)
        delay = MIN_DELAY;

    DeleteLocalObject(pc, "SourceArea");
    DeleteLocalObject(pc, "DestinationArea");
    if ( !GetIsObjectValid(src) || !GetIsObjectValid(dest) )
        return;

    if ( !GetIsAreaInterior(src) && GetIsAreaInterior(dest) )
        Doit(pc, dest, delay, REMOVE);
    else if ( GetIsAreaInterior(src)&& !GetIsAreaInterior(dest) )
        Doit(pc, dest, delay, APPLY);
    // else: no change
}
