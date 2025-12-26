// *****************************************************************************
// OnEnter script to trigger a psuedo-heartbeat while PCs are in the area.
// The parts to customize are the constants before the first line of dashes and
// the function after the second such line.
// *****************************************************************************
// drawbridge_hb
// Created 08/2017 by The_Krit
// *****************************************************************************


const int HB_INTERVAL = 240;     // The nominal number of seconds between firings.
const int HB_VARIANCE =  30;     // The actual number of seconds can vary by this.
// REQUIREMENT: the variance must be strictly less than the interval.
// The time between heartbeats will be between HB_INTERVAL - HB_VARIANCE and
// HB_INTERVAL + HB_VARIANCE (inclusive), and this time must be positive.


const string NEXT_ENTER_SCRIPT = "plague_enter_hi"; // Daisy-chain to the next OnEnter script.


// -----------------------------------------------------------------------------
// ** Keep these constants in sync with the ones in the corresponding OnExit **

// Set HB_ACTIVE to TRUE to indicate that the hearbeat is running.
const string LV_HB_ACTIVE = "TK_PSEUDO_HEARTBEAT_RUNNING";
// Set HB_KILLED to TRUE when the heartbeat should stop, but we're still waiting
// on the last delayed command to execute.
const string LV_HB_KILLED = "TK_PSEUDO_HEARTBEAT_KILL_SWITCH";

// Wrapper for the beat to handle aborting.
void CheckBeat(object oArea);
// Returns how long the next heartbeat should be delayed.
float GetHBDelay();

// This is what gets run every beat.
void DoBeat(object oArea);


void main()
{
    object oEntering = GetEnteringObject();
    // Robust initialization that does not assume OBJECT_SELF is an area.
    object oArea = GetArea(OBJECT_SELF);
    int bActive = GetLocalInt(oArea, LV_HB_ACTIVE);

    // Update the heartbeat.
    if ( GetIsPC(oEntering) ) {
        // No longer want to kill a beat in progress.
        DeleteLocalInt(oArea, LV_HB_KILLED);
        // If we're not active, start a new beat.
        if ( !bActive ) {
            SetLocalInt(oArea, LV_HB_ACTIVE, TRUE);
            DelayCommand(GetHBDelay(), CheckBeat(oArea));
        }
    }

object oActor;
    object oTarget;
    object oSpawn;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Abort if the time is not from 8 to 9. We are running this during daylight hours, more or less
    if ( GetTimeHour() < 7  ||  21 < GetTimeHour() )
        return;

    // Spawn "keep_patrol_3".
    oTarget = GetWaypointByTag("WP_KeepPatrolSpawn");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "keep_patrol_3", GetLocation(oTarget));

    // Have "keep_patrol_3" perform a sequence of actions.
    oActor = GetObjectByTag("keep_patrol_3");
    AssignCommand(oActor, ClearAllActions());
    AssignCommand(oActor, ActionMoveToObject(GetNearestObjectByTag("Doca_Drawbridge")));
    AssignCommand(oActor, ActionWait(12.0));
    AssignCommand(oActor, ActionUnlockObject(GetNearestObjectByTag("Doca_Drawbridge")));
    AssignCommand(oActor, ActionOpenDoor(GetNearestObjectByTag("Doca_Drawbridge")));
    AssignCommand(oActor, ActionMoveToObject(GetNearestObjectByTag("KeepInterior")));
    AssignCommand(oActor, ActionWait(24.0));
    AssignCommand(oActor, ActionCloseDoor(GetNearestObjectByTag("Doca_Drawbridge")));
    AssignCommand(oActor, ActionLockObject(GetNearestObjectByTag("Doca_Drawbridge")));
        SetLocalInt(GetModule(), "CRITWALLCOREOFF", 10);
}

// Wrapper for the beat to handle aborting.
void CheckBeat(object oArea)
{
    // Stop when requested.
    // The _KILLED variable is the normal way to stop this. The _ACTIVE check
    // supports a DM manually deleting the variable in an effort to end this.
    if ( GetLocalInt(oArea, LV_HB_KILLED)  ||  !GetLocalInt(oArea, LV_HB_ACTIVE) ) {
        // Cleanup.
        DeleteLocalInt(oArea, LV_HB_ACTIVE);
        DeleteLocalInt(oArea, LV_HB_KILLED);
        return;
    }

    // Cycle the beat.
    DoBeat(oArea);
    DelayCommand(GetHBDelay(), CheckBeat(oArea));
}

// Returns how long the next heartbeat should be delayed.
float GetHBDelay()
{
    int iVariance = Random(HB_VARIANCE+1); // +1 so that HB_VARIANCE can be returned.
    int iSign = (Random(2) ? 1 : -1);      // Represents addition or subtraction.
    return IntToFloat(HB_INTERVAL + iSign*iVariance);
    // NOTE: There is a slight bias making HB_INTERVAL slightly more likely than
    //       other results, as iSign does not matter when iVariance is zero.
}

// -----------------------------------------------------------------------------


// This is what gets run every beat.
void DoBeat(object oArea)
{
    SendMessageToPC(GetFirstPC(), "The pseudo heartbeat for " + GetName(oArea) + " is running.");
}

