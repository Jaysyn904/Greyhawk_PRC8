// *****************************************************************************
// OnExit script to trigger a psuedo-heartbeat while PCs are in the area.
// The parts to customize are the constants before the first line of dashes.
// *****************************************************************************
// tk_hb_exit
// Created 08/2017 by The_Krit
// *****************************************************************************


const string NEXT_EXIT_SCRIPT = "plague_exit"; // Daisy-chain to the next OnExit script.


// -----------------------------------------------------------------------------
// ** Keep these constants in sync with the ones in the corresponding OnEnter **

// Set HB_ACTIVE to TRUE to indicate that the hearbeat is running.
const string LV_HB_ACTIVE = "TK_PSEUDO_HEARTBEAT_RUNNING";
// Set HB_KILLED to TRUE when the heartbeat should stop, but we're still waiting
// on the last delayed command to execute.
const string LV_HB_KILLED = "TK_PSEUDO_HEARTBEAT_KILL_SWITCH";

// Test to see if a PC is in the area.
int IsAreaBeingPlayed(object oArea);


void main()
{
    // Call the next script.
    ExecuteScript(NEXT_EXIT_SCRIPT, OBJECT_SELF);

    // Robust initialization that does not assume OBJECT_SELF is an area.
    object oArea = GetArea(OBJECT_SELF);

    // See if the heartbeat needs to be stopped.
    if ( GetLocalInt(oArea, LV_HB_ACTIVE) ) {
        if ( !IsAreaBeingPlayed(oArea) )
            SetLocalInt(oArea, LV_HB_KILLED, TRUE);
    }
}

// Test to see if a PC is in the area.
int IsAreaBeingPlayed(object oArea)
{
    // Cycling through PCs should be faster than cycling through objects in the
    // area.
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID ) {
        if ( GetArea(oPC) == oArea )
            return TRUE;
        // Update the loop.
        oPC = GetNextPC();
    }

    return FALSE;
}

