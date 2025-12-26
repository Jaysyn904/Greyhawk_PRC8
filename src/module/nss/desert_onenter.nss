// OnEnter script for desert areas.


#include "desert_include"
#include "nw_i0_plot"


void main()
{
    object oEntering = GetEnteringObject();

    // Desert heat affects (true) player characters and their associates.
    if ( GetIsPlayerCharacter(oEntering)  ||
         GetIsPlayerCharacter(GetMaster(oEntering)) )
    {
        // Make sure this area is flagged as a desert.
        // (Can be done in the Toolset, but just in case...)
        SetDesertArea(OBJECT_SELF);

        // Apply the desert pseudo-heartbeat.
        DesertBeatStart(oEntering);

        // WoG standard area OnEnter script.
        ExecuteScript("_ss_area_enter", OBJECT_SELF);
    }
}
