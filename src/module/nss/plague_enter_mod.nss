// OnEnter script for plague areas with a moderate risk.

#include "plague_include"
#include "nw_i0_plot"


void main()
{
    object oEntering = GetEnteringObject();

    // Plague affects (true) player characters and their associates.
    if ( GetIsPlayerCharacter(oEntering)  ||
         GetIsPlayerCharacter(GetMaster(oEntering)) )
    {
        // See if the plague level has been set yet. (The Toolset can override this script.)
        if ( GetLocalInt(OBJECT_SELF, PLAGUE_LEVEL) == 0 )
            // Set this area to low risk.
            SetLocalInt(OBJECT_SELF, PLAGUE_LEVEL, PLAGUE_LEVEL_MODERATE);

        // Apply the plague pseudo-heartbeat.
        PlagueBeatStart(oEntering);

        // WoG standard area OnEnter script.
        ExecuteScript("_ss_area_enter", OBJECT_SELF);
    }
}

