///////////////////////////////////////////////////////////////////////////////
// plague_include.nss
//
// Created by: The Krit
// Date: 6/24/07
///////////////////////////////////////////////////////////////////////////////
//
// This file defines functions that simulate being continuously exposed to a
// contagious disease over a period of time.
//
// Exposure levels accumulate as time is spent in infected areas. When a PC
// has had sufficient exposure, a check is made to see if the PC might have
// contracted the disease. If so, a disease effect is applied, triggering the
// usual saving throw. If not, the exposure level is reset to 0, and the process
// starts over.
//
// Should work as long as a PC cannot enter an area twice in a single second.
//
///////////////////////////////////////////////////////////////////////////////
//
// The functions that get called from outside this file:
//
// PlagueBeatStart(object oTarget) gets called by a plagued area to start the
// plague pseudo-heartbeat on oTarget.
//
// PlagueBeatStop(object oTarget) gets called to cancel the active plague
// pseudo-heartbeat on oTarget and store the accumulated exposure.
//
// PlagueBeatReset(object oTarget) gets called to cancel all plague timers
// and remove accrued exposure for oTarget. Aside from any existing diseases,
// it will be as if oTarget had never entered plague-infested areas.
//
// PlagueBeatSave(object oPC) gets called OnClientExit to preserve the state
// of oPC's plague pseudo-heartbeat.
//
// PlagueBeatLoad(object oPC) gets called OnClientEnter to restore the state
// of oPC's plague pseudo-heartbeat.
//
///////////////////////////////////////////////////////////////////////////////
//
// Some local variables used by the functions in this file:
//
// "PLAGUE_IN" gets timestamped when a creature enters a plagued area.
// "PLAGUE_EXPOSURE" gets set when a creature exits a plagued area; contains the
//                   fractional exposure obtained so far.
//                   Also used as a campaign variable to preserve info on logout.
//
///////////////////////////////////////////////////////////////////////////////


// The plague operates on the scale of hours; currently a daily rollover for
// the timestamp is acceptable.
#include "timestamp_daily"



//-----------------------------------------------------------------------------
// CONSTANTS
//-----------------------------------------------------------------------------


// The names of PC local/campaign variables that track time in plague areas.
const string PLAGUE_TIMEIN   = "PLAGUE_IN";       // A timestamp.
const string PLAGUE_EXPOSURE = "PLAGUE_EXPOSURE"; // Fractional exposure.
const string PLAGUE_DURATION = "PLAGUE_DURATION"; // Used on client exit.

// The name of the area local variable that stores virulence level.
const string PLAGUE_LEVEL    = "PLAGUE_LEVEL";    // Time between checks.

// Some standard virulence levels.
// These are game hours between checks.
const int PLAGUE_LEVEL_MAX      =  1;
const int PLAGUE_LEVEL_HIGH     =  3;
const int PLAGUE_LEVEL_MODERATE =  6;
const int PLAGUE_LEVEL_LOW      = 12;
const int PLAGUE_LEVEL_MIN      = 24;   // Minimum level is TIMESTAMP_ROLLOVER.

// The percent chance of disease exposure when a check is made.
const int PLAGUE_PERCENTAGE = 8;
// Checking every three hours with an 8% chance of exposure each check gives
// a 49% chance (rounded off) of exposure over the course of a game day.

// The disease which is inflicted by this plague.
const int PLAGUE_DISEASE = DISEASE_DEMON_FEVER;



//-----------------------------------------------------------------------------
// PROTOTYPES
//-----------------------------------------------------------------------------


// Initiates the pseudo-heartbeat function that tracks the need to check for
// exposure to the plague. Does nothing if oTarget is already diseased.
// oTarget should be the creature to whom the pseudo-beat applies.
// This function should be run by the plagued area (or anything with the local
// integer PLAGUE_LEVEL set).
void PlagueBeatStart(object oTarget);

// Call this when oTarget leaves a plagued area.
void PlagueBeatStop(object oTarget);

// Cancels any plague timers in operation and resets exposure to 0.
// Might be something to call when healed at a temple that knows of the
// plague.
// oTarget is the creature whose status will be reset.
void PlagueBeatReset(object oTarget);

// Saves the state of the plague pseudo-heartbeat so that in the OnClientExit
// event, so it can be restored across logins.
void PlagueBeatSave(object oPC);

// Restores the state of the plague pseudo-heartbeat in the OnClientEnter event.
void PlagueBeatLoad(object oPC);



//-----------------------------------------------------------------------------
// UTILITIES, not prototyped
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// GetIsDiseased()
//
// Returns TRUE if oCreature is effected by a disease.
//
int GetIsDiseased(object oCreature)
{
    // Loop through the effects on oCreature.
    effect eDisease = GetFirstEffect(oCreature);
    while ( GetIsEffectValid(eDisease) )
    {
        // Check for a disease effect.
        if ( GetEffectType(eDisease) == EFFECT_TYPE_DISEASE )
            return TRUE;
        // Next effect.
        eDisease = GetNextEffect(oCreature);
    }

    // No disease found.
    return FALSE;
}


///////////////////////////////////////////////////////////////////////////////
// GetPlagueCheckDelay()
//
// Returns the number of seconds between plague checks.
//
// This function should be run by the plagued area (or anything with the local
// integer PLAGUE_LEVEL set).
//
float GetPlagueCheckDelay()
{
    // Get the number of hours between plague checks.
    int nHourDelay = GetLocalInt(OBJECT_SELF, PLAGUE_LEVEL);
    // Safety check.
    if ( nHourDelay <= 0  ||  nHourDelay > TIMESTAMP_ROLLOVER )
        // Use the largest possible delay. (i.e. minimal virulence)
        nHourDelay = TIMESTAMP_ROLLOVER;
    // Convert to seconds.
    float fDelay = HoursToSeconds(nHourDelay);
    // Minor adjustment to prevent problems at the minimum virulence level.
    if ( nHourDelay == TIMESTAMP_ROLLOVER )
        fDelay -= 1.0;
    // Done.
    return fDelay;
}



//-----------------------------------------------------------------------------
// INTERNAL FUNCTIONS, not prototyped
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// PlagueBeat()
//
// The pseudo-heartbeat function that checks for exposure to the plague.
//
// oTarget is the creature in the plagued area, and nTimeCalled was the value of
// oTarget's local PLAGUE_TIMEIN variable when this function was delay-called.
// (nTimeCalled prevents double-beats if a creature left and re-entered a
// plagued area while this function was sitting in the delay queue.)
//
void PlagueBeat(object oTarget, int nTimeCalled)
{
    // This beat only needs to run if oTarget is valid and has not left the
    // plagued area.
    // Check for this beat not having to run.
    if ( !GetIsObjectValid(oTarget)        ||
          GetLocalInt(oTarget, PLAGUE_TIMEIN) != nTimeCalled )
        // The PC left the area at some point since this was delay-called.
        return;

    // Reset the exposure level.
    SetLocalFloat(oTarget, PLAGUE_EXPOSURE, 0.0);

    // Only proceed if oTarget is not currently diseased (presumably from
    // another source).
    if ( GetIsDiseased(oTarget) )
        return;

    // Check for disease exposure.
    if ( Random(100) < PLAGUE_PERCENTAGE )
    {
        // oTarget was exposed.

        // Apply the disease effect. (Saving throw is intrinsic.)
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectDisease(PLAGUE_DISEASE), oTarget);

        // Some sort of message was requested here.
        if ( GetIsDiseased(oTarget) )
            SendMessageToPC(oTarget, "You think you may have contracted the Black Breath of Iuz!");

        // Nothing else. If the disease doesn't stick, oTarget will be considered
        // immune until the next area transition.
    }
    else
    {
        // oTarget was not exposed.

        // Verify the duration local variable.
        // (Should not be needed, but better safe than sorry.)
        float fDelay = GetPlagueCheckDelay();
        SetLocalFloat(oTarget, PLAGUE_DURATION, fDelay);

        // Get the current timestamp.
        int nNow = Timestamp();
        // Start a new pseudo-heartbeat.
        SetLocalInt(oTarget, PLAGUE_TIMEIN, nNow);
        DelayCommand(fDelay, PlagueBeat(oTarget, nNow));
    }
}



//-----------------------------------------------------------------------------
// FUNCTIONS
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// PlagueBeatStart()
//
// Initiates the pseudo-heartbeat function that tracks the need to check for
// exposure to the plague. Does nothing if oTarget is already diseased.
//
// oTarget should be the creature to whom the pseudo-beat applies.
//
// This function should be run by the plagued area (or anything with the local
// integer PLAGUE_LEVEL set).
//
void PlagueBeatStart(object oTarget)
{
    // Pre-emptive check and abort for existing disease.
    if ( GetIsDiseased(oTarget) )
        return;

    // Store the area's delay on the PC for use in the client exit event.
    float fAreaCheckDelay = GetPlagueCheckDelay();
    SetLocalFloat(oTarget, PLAGUE_DURATION, fAreaCheckDelay);

    // Get the fractional exposure so far.
    float fExposure = GetLocalFloat(oTarget, PLAGUE_EXPOSURE);
    // Make sure the fractional exposure is not too large.
    // I'll allow negative numbers for now, as it could be used to grant a
    // certain level of immunity to the disease.
    if ( fExposure >= 1.0 )
        fExposure = 0.9;    // Some arbitrary number near, but less than, one.

    // Get the number of seconds before the next plague check.
    float fDelay = fAreaCheckDelay * (1.0 - fExposure);

    // Get the current timestamp.
    int nNow = Timestamp();

    // Start a new pseudo-heartbeat.
    SetLocalInt(oTarget, PLAGUE_TIMEIN, nNow);
    DelayCommand(fDelay, PlagueBeat(oTarget, nNow));
}


///////////////////////////////////////////////////////////////////////////////
// PlagueBeatStop()
//
// Call this when oTarget leaves a plagued area.
//
// This function should be run by the plagued area (or whatever called
// PlagueBeatStart() to start the pseudo-heartbeat).
//
void PlagueBeatStop(object oTarget)
{
    // Get the time the current plague pseudo-heartbeat was started.
    int nLastStart = GetLocalInt(oTarget, PLAGUE_TIMEIN);
    // Check for no active plague pseudo-heartbeat.
    if ( nLastStart == 0 )
        // Abort.
        return;

    // Get the time spent in the plagued area.
    float fElapsedTime = IntToFloat(Timestamp() - nLastStart);
    // Adjust for rollover.
    if ( fElapsedTime < 0.0 )
        fElapsedTime += HoursToSeconds(TIMESTAMP_ROLLOVER);

    // Need to use the stored duration because this can be called in the
    // client exit event.
    float fDuration = GetLocalFloat(oTarget, PLAGUE_DURATION);
    // Avoid division by 0.
    if ( fDuration == 0.0 )
        // Use the maximum acceptable value for the duration.
        fDuration = HoursToSeconds(TIMESTAMP_ROLLOVER) - 1.0;
    // Calculate the new exposure level.
    float fExposure = fElapsedTime / fDuration +
                      GetLocalFloat(oTarget, PLAGUE_EXPOSURE);

    // Store the new exposure.
    SetLocalFloat(oTarget, PLAGUE_EXPOSURE, fExposure);
    // Cancel the current plague pseudo-heartbeat.
    SetLocalInt(oTarget, PLAGUE_TIMEIN, 0);
}


///////////////////////////////////////////////////////////////////////////////
// PlagueBeatReset()
//
// Cancels any plague timers in operation and resets exposure to 0.
//
// Might be something to call when healed at a temple that knows of the
// plague.
//
// oTarget is the creature whose status will be reset.
//
void PlagueBeatReset(object oTarget)
{
    // Reset the time-in variable so current timers will do nothing.
    DeleteLocalInt(oTarget, PLAGUE_TIMEIN);
    // Reset the exposure level.
    DeleteLocalFloat(oTarget, PLAGUE_EXPOSURE);
    // Clean up the duration variable.
    DeleteLocalFloat(oTarget, PLAGUE_DURATION);
}


///////////////////////////////////////////////////////////////////////////////
// PlagueBeatSave()
//
// Saves the state of the plague pseudo-heartbeat so that in the OnClientExit
// event, so it can be restored across logins.
//
void PlagueBeatSave(object oPC)
{
    // Update the exposure level stored on oPC.
    // (Client exit fires before area exit.)
    PlagueBeatStop(oPC);

    // Store the exposure.
    SetCampaignFloat("PC_VARS", PLAGUE_EXPOSURE + GetLocalString(oPC, "sID"),
                     GetLocalFloat(oPC, PLAGUE_EXPOSURE));
}


///////////////////////////////////////////////////////////////////////////////
// PlagueBeatLoad()
//
// Restores the state of the plague pseudo-heartbeat in the OnClientEnter event.
//
void PlagueBeatLoad(object oPC)
{
    // Get the stored exposure.
    float fExposure = GetCampaignFloat("PC_VARS", PLAGUE_EXPOSURE + GetLocalString(oPC, "sID"));

    // See if there is anything to do.
    if ( fExposure != 0.0 )
    {
        // Set the exposure.
        SetLocalFloat(oPC, PLAGUE_EXPOSURE, fExposure);
        // Reset the time in so no existing timers do anything. (Might be a quick out-and-in.)
        DeleteLocalInt(oPC, PLAGUE_TIMEIN);
    }
}

