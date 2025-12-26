#include "plague_include"

void main()
{
    // Stop the plague pseudo-heartbeat on the exiting creature.
    PlagueBeatStop(GetExitingObject());

    // WoG standard area OnExit script.
    ExecuteScript("_ss_area_exit", OBJECT_SELF);
}
