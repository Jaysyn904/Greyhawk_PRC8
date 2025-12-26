///////////////////////////////////////////////////////////////////////////////
// desert_include.nss
//
// Created by: The Krit
// Date: 11/15/06
///////////////////////////////////////////////////////////////////////////////
//
// This file defines the functions that simulate the punishing conditions in
// the desert in a pseudo-heartbeat-style.
//
// Should work as long a creature cannot enter an area twice in a single second.
//
// Resting removes effects, but does not reset timers.
//
///////////////////////////////////////////////////////////////////////////////
//
// The functions that get called from outside this file:
//
// DesertBeatStart(object oTarget) gets called by a desert area to start the
// desert pseudo-beat on oTarget. This will reset the timer to full duration
// if there is already an active pseudo-beat on oTarget.
//
// DesertBeatStop(object oTarget) gets called to stop the active pseudo-beat
// on oTarget. This also starts a timer that prevents someone from resetting
// the desert effects by "stepping out for a second".
//
// DesertBeatSave(object oPC) gets called OnClientExit to preserve the state
// of oPC's pseudo-beat.
//
// DesertBeatLoad(object oPC) gets called OnClientEnter to restore the state
// of oPC's pseudo-beat.
//
// RemoveAllDesertEffects(object oTarget) gets called if you want to remove
// just the desert's effects from oTarget, leaving any other negative effects
// alone. This also resets the timer associated with the pseudo-beat if oTarget
// is in a desert area.
//
// RemoveDesertEffect(object oTarget) gets called if you want to remove the
// effect from only one cycle of the pseudo-beat. It returns TRUE if one such
// effect was found and removed. This does not affect the timers associated
// with the pseudo-beat.
//
// SetDesertArea(object oArea) can be called if an area is not flagged as a
// desert in the Toolset. There is only a tiny bit of overhead involved with
// this function.
//
///////////////////////////////////////////////////////////////////////////////
//
// Some local variables used by the functions in this file:
//
// "DESERTIN" gets timestamped when a creature enters a desert.
// "DESERTOUT" gets timestamped when a creature exits a desert.
// "DESERTTIME" records how long the last delay was.
//
// Campaign variables starting with the same names store equivalent data
// when a player logs out while subject to the functions in this file.
//
// These variables get deleted if a creature stays out of the desert for
// long enough. (See DESERT_RECOVERYFACTOR.)
//
// The four possible states:
//
// DESERTIN is zero and DESERTOUT is zero:
//      The creature has effectively never been in a desert.
//
// DESERTIN is positive and DESERTOUT is zero:
//      The creature is in a desert area, and DESERTTIME is how many seconds
//      will have elapsed after DESERTIN when the next ill effect is applied.
//
// DESERTIN is positive and DESERTOUT is positive:
//      The creature was recently in a desert area, but has left. DESERTTIME
//      is how many seconds will have elapsed after DESERTOUT when the first
//      ill effect is removed. Re-entering a desert while in this state will
//      mean a shorter time before the next ill effect is applied.
//
// DESERTIN is zero and DESERTOUT is positive:
//      The creature is still suffering some lingering effects of a desert.
//      DESERTTIME is how many seconds will have elapsed after DESERTOUT when
//      the next ill effect is removed. Re-entering a desert while in this
//      state will cancel the recovery, but the full timer for ill effects
//      will be used.
//
///////////////////////////////////////////////////////////////////////////////


// The desert timer is a few hours; currently a daily rollover for
// the timestamp is acceptable.
#include "timestamp_daily"



//-----------------------------------------------------------------------------
// CONSTANTS
//-----------------------------------------------------------------------------


// The names of local/campaign variables that track entering/exiting desert areas.
const string DESERT_TIMEIN  = "DESERTIN";
const string DESERT_TIMEOUT = "DESERTOUT";
const string DESERT_TIMESET = "DESERTTIME"; // The length of the most recent delay.
// As local variables, the first two are timestamps.
// As campaign variables, they are durations. (The third is not a campaign variable.)

// For canteens:
const string CANTEEN_TAG = "WaterCanteen";
const string DESERT_ACTIVE  = "DESERT_ACTIVE";  // Local variable that track canteen status.


const int DESERT_DELAY = 4;         // The delay (in hours) for the pseudo-beat function.
const float DESERT_RECOVERYFACTOR = 1.0;// How slowly time out of the desert cancels time in the desert.
                                        //     Must be positive and less than
                                        //     TIMESTAMP_ROLLOVER / DESERT_DELAY.



//-----------------------------------------------------------------------------
// PROTOTYPES
//-----------------------------------------------------------------------------


// Initiates the pseudo-beat function that implements the punishing conditions
// of the desert.
// oTarget should be the creature to whom the pseudo-beat applies.
// This function should be run by the desert area.
void DesertBeatStart(object oTarget);

// Initiates the pseudo-beat function that implements the punishing conditions
// of the desert, ignoring previous timers.
// oTarget should be the creature to whom the pseudo-beat applies.
// This function should be run by the desert area.
void DesertBeatRestart(object oTarget);

// Call this when oTarget leaves a desert area.
void DesertBeatStop(object oTarget);

// Saves the state of the pseudo-beat so that it can be restored across logins.
void DesertBeatSave(object oPC);

// Loads and restores the state of the pseudo-beat after a new login.
void DesertBeatLoad(object oPC);

// Removes all effects on oTarget that were created by a desert area and
// and resets the timer if oTarget is currently in a desert area.
void RemoveAllDesertEffects(object oTarget);

// Removes a single effect on oTarget that was created by a desert area.
// Returns TRUE if a desert effect was found.
// Returns FALSE if no desert area effects were found.
int RemoveDesertEffect(object oTarget);

// Can be used to ensure an area is flagged as a desert.
void SetDesertArea(object oArea);



//-----------------------------------------------------------------------------
// UTILITIES, not prototyped
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// BypassItemProperties()
//
// Temporarily bypasses permanent item properties of the given type and subtype
// from items equipped by oCreature. To take advantage of this bypass, commands
// must be delayed for 0.0 seconds (i.e. delayed until right after this script
// finishes).
//
// nSubType must be an IP_CONST_* constant corresponding to nType.
// nType must be an ITEM_PROPERTY_* constant (defaults to misc. immunity).
//
void BypassItemProperties(object oCreature, int nSubType, int nType = ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS)
{
    object oItem;
    itemproperty ipBypass;

    // Loop through oCreature's inventory slots.
    int nSlot = NUM_INVENTORY_SLOTS;
    while ( nSlot-- > 0 )
    {
        // Get the item in this slot.
        oItem = GetItemInSlot(nSlot, oCreature);
        if ( oItem != OBJECT_INVALID )
        {
            // Loop through oItem's item properties.
            ipBypass = GetFirstItemProperty(oItem);
            while ( GetIsItemPropertyValid(ipBypass) )
            {
                // See if ipBypass is what we want to bypass.
                if ( GetItemPropertyType(ipBypass) == nType        &&
                     GetItemPropertySubType(ipBypass) == nSubType  &&
                     GetItemPropertyDurationType(ipBypass) == DURATION_TYPE_PERMANENT )
                {
                    // Remove ipBypass for a split second.
                    RemoveItemProperty(oItem, ipBypass);
                    DelayCommand(0.1, AddItemProperty(DURATION_TYPE_PERMANENT, ipBypass, oItem));
                }
                // Next item property.
                ipBypass = GetNextItemProperty(oItem);
            }//while (ipBypass)
        }//if (oItem)
    }//while (nSlot)
}


///////////////////////////////////////////////////////////////////////////////
// IsDesertArea()
//
// Returns TRUE if oArea is an area and is a desert area.
//
int IsDesertArea(object oArea)
{
    // This local variable is only set on desert areas.
    return GetLocalInt(oArea, "IsDesertArea");
}



//-----------------------------------------------------------------------------
// INTERNAL FUNCTIONS, not prototyped
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// DesertBeat()
//
// The pseudo-beat function that implements the punishing conditions of the
// desert.
//
// oTarget is the creature in the desert, and nTimeCalled was the value of
// oTarget's local DESERT_TIMEIN variable when this function was delay-called.
// (nTimeCalled prevents double-beats if a creature left and re-entered the
// desert while this function was sitting in the delay queue.)
//
void DesertBeat(object oTarget, int nTimeCalled)
{
    // This beat only needs to run if oTarget is valid, is in the area, and
    // did not leave and come back.
    // Check for this beat not having to run.
    if ( !GetIsObjectValid(oTarget)        ||
          GetArea(oTarget) != OBJECT_SELF  ||
          GetLocalInt(oTarget, DESERT_TIMEIN) != nTimeCalled )
        // The PC left the area at some point since this was delay-called.
        return;

    // Bypass item properties.
    BypassItemProperties(oTarget, IP_CONST_IMMUNITYMISC_LEVEL_ABIL_DRAIN);

    // Apply the effects of the punishing conditions.
    // Delayed in case an item property is being bypassed.
    DelayCommand(0.0, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
            ExtraordinaryEffect(EffectAbilityDecrease(ABILITY_CONSTITUTION, 1)),
            oTarget));
    // No visual or audible effects, right?

    // Delete a local variable so oTarget looks like a newly entering creature.
    DeleteLocalInt(oTarget, DESERT_TIMEIN);

    // Start the next pseudo-beat.
    DesertBeatStart(oTarget);
}


///////////////////////////////////////////////////////////////////////////////
// DesertRecovery()
//
// The pseudo-beat function that undoes the punishing conditions of the
// desert. (Also resets variables.)
//
// oTarget is the creature who was in the desert, and nTimeCalled was the value of
// oTarget's local DESERT_TIMEOUT variable when this function was delay-called.
// (nTimeCalled prevents double-recovery if a creature re-entered and re-left
// the desert while this function was sitting in the delay queue.)
//
void DesertRecovery(object oTarget, int nTimeCalled)
{
    // This only needs to run if oTarget is valid, and did not make another
    // trip into the desert.
    // Check for this recovery not having to run.
    if ( !GetIsObjectValid(oTarget)  ||
          GetLocalInt(oTarget, DESERT_TIMEOUT) != nTimeCalled )
        // oTarget either left the server or went back to the desert. No recovery.
        return;

    // To disable the timed recovery, uncomment the following three lines.
    //DeleteLocalInt(oTarget, DESERT_TIMEIN);
    //DeleteLocalInt(oTarget, DESERT_TIMEOUT);
    //return;

    // Remove one desert punishment effect.
    if ( RemoveDesertEffect(oTarget) )
    {
        // A desert effect was found, so we need to call this function again.
        int nNow = Timestamp();
        float fDelay = HoursToSeconds(DESERT_DELAY) * DESERT_RECOVERYFACTOR;

        // Repeat this function after a suitable delay.
        SetLocalInt(oTarget, DESERT_TIMESET, FloatToInt(fDelay));
        SetLocalInt(oTarget, DESERT_TIMEOUT, nNow);
        DelayCommand(fDelay, DesertRecovery(oTarget, nNow));
    }
    else
    {
        // No desert effects left, so clean up local variables.
        DeleteLocalInt(oTarget, DESERT_TIMEOUT);
        DeleteLocalInt(oTarget, DESERT_TIMEIN);

        // Search oTarget's inventory for canteens.
        object oItem = GetFirstItemInInventory(oTarget);
        while ( oItem != OBJECT_INVALID )
        {
            if ( GetTag(oItem) == CANTEEN_TAG )
            {
                // Reset the canteen.
                SetName(oItem);
                DeleteLocalInt(oItem, DESERT_ACTIVE);
                DeleteLocalInt(oItem, "CHARGES");
            }
            oItem = GetNextItemInInventory(oTarget);
        }
    }
}


///////////////////////////////////////////////////////////////////////////////
// DesertWarning()
//
// Sends fair warning to the PC before the punishing conditions of the
// desert have an effect.
//
// oTarget is the creature in the desert, and nTimeCalled was the value of
// oTarget's local DESERT_TIMEIN variable when this function was delay-called.
// (nTimeCalled prevents double-beats if a creature left and re-entered the
// desert while this function was sitting in the delay queue.)
//
void DesertWarning(object oTarget, int nTimeCalled)
{
    // This beat only needs to run if oTarget is valid, is in the area, and
    // did not leave and come back.
    // Check for this beat not having to run.
    if ( !GetIsObjectValid(oTarget)        ||
          GetArea(oTarget) != OBJECT_SELF  ||
          GetLocalInt(oTarget, DESERT_TIMEIN) != nTimeCalled )
        // The PC left the area at some point since this was delay-called.
        return;

    // Send a warning.
    if ( GetIsAreaInterior(OBJECT_SELF) )
        SendMessageToPC(oTarget, "Even in here you can feel the burn of the desert.");
    else if ( GetIsDay() )
        SendMessageToPC(oTarget, "The sun is intense. It is a withering heat.");
    else
        SendMessageToPC(oTarget, "You wonder if you could cool off by jumping into a fire.");
}



//-----------------------------------------------------------------------------
// FUNCTIONS
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// DesertBeatStart()
//
// Initiates the pseudo-beat function that implements the punishing conditions
// of the desert.
//
// oTarget should be the creature to whom the pseudo-beat applies.
//
// This function should be run by the desert area.
//
void DesertBeatStart(object oTarget)
{
    int nLastStart = GetLocalInt(oTarget, DESERT_TIMEIN);// The last time oTarget enetered a desert.
    int nLastStop = GetLocalInt(oTarget, DESERT_TIMEOUT);// The last time oTarget left a desert.
    int nNow = Timestamp();                              // The current time.
    float fDelay = HoursToSeconds(DESERT_DELAY);         // The pseudo-beat delay in seconds.

    // If the delay needs to be reduced because oTarget re-entered a desert.
    if ( nLastStart > 0  &&  nLastStop > 0 )
    {
        // Get the time remaining on the recovery timer.
        float fTimeInDesert = IntToFloat( GetLocalInt(oTarget, DESERT_TIMESET) -
                                          (nNow - nLastStop) );
        // Adjust for rollover.
        if ( nNow < nLastStop )
            fTimeInDesert -= HoursToSeconds(TIMESTAMP_ROLLOVER);

        // Adjust for the scaling factor.
        fTimeInDesert /= DESERT_RECOVERYFACTOR;

        // The result is the effective time spent in the desert so far.
        // Subtract this from the delay.
        if ( fTimeInDesert > 0.0 )   // minor error check
            fDelay -= fTimeInDesert;

        // Sanity check -- minimum delay is 1 second.
        if ( fDelay < 1.0 )
            fDelay = 1.0;
    }

    // Delete the "time out" marker.
    // (Cancels the reset of variables/effects initiated by exiting the desert.)
    DeleteLocalInt(oTarget, DESERT_TIMEOUT);

    // Start a new pseudo-beat.
    SetLocalInt(oTarget, DESERT_TIMESET, FloatToInt(fDelay));
    SetLocalInt(oTarget, DESERT_TIMEIN, nNow);
    DelayCommand(fDelay, DesertBeat(oTarget, nNow));
    // Comment the following lines to prevent a warning from being given.
    if ( fDelay >= HoursToSeconds(1) )
        // Schedule a warning on a random delay.
        DelayCommand(fDelay - HoursToSeconds(1) + IntToFloat(Random(60)),
                     DesertWarning(oTarget, nNow));
}


///////////////////////////////////////////////////////////////////////////////
// DesertBeatRestart()
//
// Initiates the pseudo-beat function that implements the punishing conditions
// of the desert, ignoring previous timers.
//
// oTarget should be the creature to whom the pseudo-beat applies.
//
// This function should be run by the desert area.
//
void DesertBeatRestart(object oTarget)
{
    // Reset a timer variable so we look like a newly entering creature.
    SetLocalInt(oTarget, DESERT_TIMEIN, 0);
    // Start the timer.
    DesertBeatStart(oTarget);
}


///////////////////////////////////////////////////////////////////////////////
// DesertBeatStop()
//
// Call this when oTarget leaves a desert area.
//
void DesertBeatStop(object oTarget)
{
    int nLastStart = GetLocalInt(oTarget, DESERT_TIMEIN);// The last time oTarget entered a desert.
    int nLastStop = GetLocalInt(oTarget, DESERT_TIMEOUT);// The last time oTarget exited a desert.
    int nNow = Timestamp();                              // The current time.

    // Check for an active pseudo-beat.
    if ( !(nLastStart > 0  &&  nLastStop == 0) )
        // oTarget does not have an active pseudo-beat running, so do nothing.
        return;

    // Get the time remaining on the desert timer.
    float fRecoveryTime = IntToFloat( GetLocalInt(oTarget, DESERT_TIMESET) -
                                      (nNow - nLastStart) );
    // Adjust for rollover.
    if ( nNow < nLastStart )
        fRecoveryTime -= HoursToSeconds(TIMESTAMP_ROLLOVER);

    // Calculate the total time in the desert.
    fRecoveryTime = HoursToSeconds(DESERT_DELAY) - fRecoveryTime;

    // Adjust for the scaling factor.
    fRecoveryTime *= DESERT_RECOVERYFACTOR;

    // Sanity check -- minimum recovery time is 1 second.
    if ( fRecoveryTime < 1.0 )
        fRecoveryTime = 1.0;

    // Start the recovery.
    SetLocalInt(oTarget, DESERT_TIMESET, FloatToInt(fRecoveryTime));
    SetLocalInt(oTarget, DESERT_TIMEOUT, nNow);
    DelayCommand(fRecoveryTime, DesertRecovery(oTarget, nNow));
}


///////////////////////////////////////////////////////////////////////////////
// DesertBeatSave()
//
// Saves the state of the pseudo-beat so that it can be restored across logins.
//
void DesertBeatSave(object oPC)
{
    // For database access.
    string sID = GetLocalString(oPC, "sID");
    // The three parameters for the beat and recovery functions.
    int nTimeIn   = GetLocalInt(oPC, DESERT_TIMEIN);
    int nTimeOut  = GetLocalInt(oPC, DESERT_TIMEOUT);
    int nTimeLeft = GetLocalInt(oPC, DESERT_TIMESET);
    // The current time.
    int nNow = Timestamp();

    //
    // Storing DESERT_TIMEIN
    //
    if ( nTimeIn == 0 )
        // Set the corresponding database variable to 0.
        SetCampaignInt("PC_VARS", DESERT_TIMEIN + sID, 0);

    else if ( nTimeOut == 0 )
    {   // oPC has an active desert timer.

        // Calculate the remaining time.
        nTimeLeft -= nNow - nTimeIn;
        // Adjust for rollover.
        if ( nNow < nTimeIn )
            nTimeLeft -= FloatToInt(HoursToSeconds(TIMESTAMP_ROLLOVER));

        // Sanity check -- minimum time left is 1 second.
        if ( nTimeLeft < 1 )
            nTimeLeft = 1;

        // Save the remaining time to the database.
        SetCampaignInt("PC_VARS", DESERT_TIMEIN + sID, nTimeLeft);
    }
    else
        // Just need to store a positive number in the database.
        SetCampaignInt("PC_VARS", DESERT_TIMEIN + sID, nTimeIn);


    //
    // Storing DESERT_TIMEOUT
    //
    if ( nTimeOut == 0 )
        // Set the corresponding database variable to 0.
        SetCampaignInt("PC_VARS", DESERT_TIMEOUT + sID, 0);

    else
    {   // oPC has an active recovery timer.

        // Calculate the remaining time.
        nTimeLeft -= nNow - nTimeOut;
        // Adjust for rollover.
        if ( nNow < nTimeOut )
            nTimeLeft -= FloatToInt(HoursToSeconds(TIMESTAMP_ROLLOVER));

        // Sanity check -- minimum time left is 1 second.
        if ( nTimeLeft < 1 )
            nTimeLeft = 1;

        // Save the remaining time to the database.
        SetCampaignInt("PC_VARS", DESERT_TIMEOUT + sID, nTimeLeft);
    }
}


///////////////////////////////////////////////////////////////////////////////
// DesertBeatLoad()
//
// Loads and restores the state of the pseudo-beat after a new login.
//
void DesertBeatLoad(object oPC)
{
    // For database access.
    string sID = GetLocalString(oPC, "sID");
    // The current time.
    int nNow = Timestamp();

    // Get the two database variables.
    int nTimeIn  = GetCampaignInt("PC_VARS", DESERT_TIMEIN  + sID);
    int nTimeOut = GetCampaignInt("PC_VARS", DESERT_TIMEOUT + sID);


    //
    // Restoring DESERT_TIMEOUT
    //
    if ( nTimeOut == 0 )
        // Might be overwritten when restoring DESERT_TIMEIN, which is o.k.
        SetLocalInt(oPC, DESERT_TIMEOUT, 0);

    else
    {   // oPC was in recovery; nTimeOut is the time remaining.

        // Start a new recovery delay.
        SetLocalInt(oPC, DESERT_TIMESET, nTimeOut);
        SetLocalInt(oPC, DESERT_TIMEOUT, nNow);
        DelayCommand(IntToFloat(nTimeOut), DesertRecovery(oPC, nNow));
    }


    //
    // Restoring DESERT_TIMEIN
    //
    if ( nTimeIn == 0 )
        SetLocalInt(oPC, DESERT_TIMEIN, 0);

    else
    {
        // The local variable just needs to be a positive number.
        SetLocalInt(oPC, DESERT_TIMEIN, nTimeIn);

        if ( nTimeOut == 0 )
        {   // oPC had an active desert timer; nTimeIn is the time remaining.

            // Simulate having just left the desert.
            SetLocalInt(oPC, DESERT_TIMEOUT, nNow);
            // The simulated time remaining is:
            int nTimeSet = FloatToInt( (HoursToSeconds(DESERT_DELAY) - IntToFloat(nTimeIn))
                                       * DESERT_RECOVERYFACTOR);
            SetLocalInt(oPC, DESERT_TIMESET, nTimeSet);
            // oPC should be returning to the desert area, and that area's
            // OnEnter event will start the timer with the desired time remaining.
        }
    }
}


///////////////////////////////////////////////////////////////////////////////
// RemoveAllDesertEffects()
//
// Removes all effects on oTarget that were created by a desert area and
// and resets the timer if oTarget is currently in a desert area.
//
// Keep logic synched with RemoveDesertEffect()!
//
void RemoveAllDesertEffects(object oTarget)
{
    effect eEffect = GetFirstEffect(oTarget);// Cycles through the effects on oTarget.

    // Cycle through oTarget's effects
    while ( GetIsEffectValid( eEffect ) )
    {
        // See if this was applied by a desert area.
        if ( IsDesertArea(GetEffectCreator(eEffect)) )
            // Remove this effect as soon as this script finishes.
            // (A delay of 0.0 means to do this as soon as the current
            //  script finishes.)
            // (The DelayCommand could be removed if removing the effect
            //  does not mess with GetNextEffect().)
            DelayCommand(0.0, RemoveEffect(oTarget, eEffect));

        // Advance to the next effect.
        eEffect = GetNextEffect(oTarget);
    }

     // Reset the timer, if there is one.
    if ( IsDesertArea(GetArea(oTarget)) )
        AssignCommand(GetArea(oTarget), DesertBeatRestart(oTarget));

    // Done.
    return;
}


///////////////////////////////////////////////////////////////////////////////
// RemoveDesertEffect()
//
// Removes a single effect on oTarget that was created by a desert area.
//
// Returns TRUE if a desert effect was found.
// Returns FALSE if no desert area effects were found.
//
// Keep logic synched with RemoveAllDesertEffects()!
//
int RemoveDesertEffect(object oTarget)
{
    effect eEffect = GetFirstEffect(oTarget);// Cycles through the effects on oTarget.

    // Cycle through oTarget's effects
    while ( GetIsEffectValid( eEffect ) )
    {
        // See if this was applied by a desert area.
        if ( IsDesertArea(GetEffectCreator(eEffect)) )
        {
            // Remove this effect.
            RemoveEffect(oTarget, eEffect);
            // Report one effect found.
            return TRUE;
        }

        // Advance to the next effect.
        eEffect = GetNextEffect(oTarget);
    }

    // There are no more desert effects. Return FALSE.
    return FALSE;
}


///////////////////////////////////////////////////////////////////////////////
// SetDesertArea()
//
// Can be used to ensure an area is flagged as a desert.
//
void SetDesertArea(object oArea)
{
    // This local variable is only set on desert areas.
    SetLocalInt(oArea, "IsDesertArea", 1);
}

