#include "desert_include"

void main()
{
    // Stop the pseudo-beat on the exiting creature.
    // (Has no effect if no pseudo-beat is running.)
    DesertBeatStop(GetExitingObject());

ExecuteScript("_ss_area_exit", OBJECT_SELF);
}
