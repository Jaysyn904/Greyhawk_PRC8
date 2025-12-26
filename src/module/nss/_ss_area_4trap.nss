//::////////////////////////////////////////////////////////////////////////////
//:: Name Sir Elric's Respawning Traps v2.6
//:: Original fileName: se_oea_rsp_trap
//::////////////////////////////////////////////////////////////////////////////
/*
   - Add to the OnEnterArea event of any area you want respawning traps
   - Place either or both of the invisible objects tagged INVIS_TRAP_SPAWNER or
     INVIS_TRAP_SPAWNER_RANDOM set them up to suit the area and your done.
*/
//::////////////////////////////////////////////////////////////////////////////
//:: Created By   : Sir Elric
//:: Created On   : 19th June, 2006
//:: Event Used   : OnEnterArea
//:: Patch        : 1.67 or above required
//::////////////////////////////////////////////////////////////////////////////
//:: I've optimized the version in this file a bit, mostly by taking out the
//:: debugging messages. If DEBUG_MODE is set (to TRUE) in se_inc_resp_trap,
//:: this script will call the original se_oea_rsp_traps so that the debugging
//:: messages can be sent (and hopefully that alone does not fix whatever is
//:: being debugged -- I am trying to not change any functionality). -- TK


#include "se_inc_resp_trap"
#include "_ss_include"


// -----------------------------------------------------------------------------
//  MAIN
// -----------------------------------------------------------------------------


void main()
{
    // Only respond to PCs entering.
    if ( !GetIsPC(GetEnteringObject()) )
        return;


    object oArea = OBJECT_SELF;
    // If this is needed for a non-area object for some reason, change the above line to:
    //object oArea = GetArea(OBJECT_SELF);
    // and be aware that the non-area object must not get destroyed (for the delayed commands).


    // WoG standard area OnEnter script.
    ExecuteScript("_ss_area_enter", oArea);


    // BEGIN the respawning trap code.
    if ( DEBUG_MODE )
    {
        // Use the original script with debugging lines intact.
        ExecuteScript("se_oea_rsp_traps", OBJECT_SELF);
    }
    else if ( !GetLocalInt(oArea, "NO_TRAPS_TO_SET")  &&
              !GetLocalInt(oArea, "TRAPS_SET") )
    {
        int bTrapFound = FALSE;

        // Loop through the objects in the area.
        object oObject = GetFirstObjectInArea();
        while ( oObject != OBJECT_INVALID )
        {
            if ( GetLocalInt(oObject, "TRAP_ALWAYS") )
            {
                // Trap it.
                ExecuteScript("se_respawn_trap", oObject);
                bTrapFound = TRUE;
            }
            else if ( SE_GetIsASpawnerObject(oObject) )
            {
                // Spawn traps (after the "TRAP_ALWAYS" objects are handled).
                DelayCommand(0.5, ExecuteScript("se_respawn_trap", oObject));
                bTrapFound = TRUE;
            }

            // Update the loop.
            oObject = GetNextObjectInArea();
        }

        if ( !bTrapFound )
            // No need to process this area the next time someone enters.
            SetLocalInt(oArea, "NO_TRAPS_TO_SET", TRUE);
        else
        {
            // Record that trap initializations have taken place.
            SetLocalInt(oArea, "TRAPS_SET", TRUE);
            SetLocalInt(oArea, "TRAP_RESPAWN_INITIATED", TRUE);

            // If optional area timer is not set use the default SE_AREA_TIMER.
            float fTimer = GetLocalFloat(oArea, "TRAP_AREA_TIMER");
            if ( fTimer == 0.0 )
                fTimer = SE_AREA_TIMER;

            // Trap initialization expires after a while.
            DelayCommand(fTimer, DeleteLocalInt(oArea, "TRAPS_SET"));
            DelayCommand(fTimer, DeleteLocalInt(oArea, "TRAP_RESPAWN_INITIATED"));
        }
    }
    // END the respawning trap code.
}
