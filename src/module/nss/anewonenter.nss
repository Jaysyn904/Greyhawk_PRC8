// Killer Map Books v1.0 area OnEnter script
//::////////////////////////////////////////////
// Original version is kmb_area_enter.
// This version is so that anewonenter can be the module's standard area enter
// script (a good thing in case there is a reason to make a global change), yet
// not get bogged down with the overhead of an ExecuteScript(). -- TK
// NOTE: Other scripts invoke this via ExecuteScript. Scripts that do so should
//       only invoke this after verifying that the entering object is a PC (to
//       reduce overhead). -- TK

#include "_kmb_inc"
#include "nw_i0_plot"

void main()
{
    object oEntering  = GetEnteringObject();

    if ( GetIsPlayerCharacter(oEntering) )
    {
        // Mark the PC as having entered this area.
        SetLocalObject(oEntering, "WoG_Last_Area", OBJECT_SELF);
        // Mark the area as needing a cleanup (eventually).
        SetLocalInt(OBJECT_SELF, "WoG_Area_Entered", TRUE);
        // Use the original script with debugging lines intact. (For random trap areas)
        object oArea      = OBJECT_SELF;
        int    nMapRegion = GetMapRegion(oArea);

        // If there is no MapRegion defined for the area, stop here
        if ( nMapRegion != 0 )
            {
            // Does the area get auto-hidden each entry?
            if ( nMapRegion < 0 )
                ExploreAreaForPlayer(oArea, oEntering, FALSE);
            // Should the area be auto-explored?
            else if ( GetPlayerHasMap(oEntering, nMapRegion) )
                ExploreAreaForPlayer(oArea, oEntering, TRUE);
            // END killer map books
            }
    }
}

