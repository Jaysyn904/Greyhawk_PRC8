// *****************************************************************************
// OnEnter script to trigger a psuedo-heartbeat while PCs are in the area.
// The parts to customize are the constants before the first line of dashes and
// the function after the second such line.
// *****************************************************************************
// tk_hb_enter
// Created 08/2017 by The_Krit
// *****************************************************************************


const int HB_INTERVAL = 40;     // The nominal number of seconds between firings.
const int HB_VARIANCE =  6;     // The actual number of seconds can vary by this.
// REQUIREMENT: the variance must be strictly less than the interval.
// The time between heartbeats will be between HB_INTERVAL - HB_VARIANCE and
// HB_INTERVAL + HB_VARIANCE (inclusive), and this time must be positive.


const string NEXT_ENTER_SCRIPT = "plague_enter_mod"; // Daisy-chain to the next OnEnter script.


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

    // Call the next script.
    if (GetLocalInt(GetModule(), "IUZ_CATAPULTS") <= 2)
    {

        object oTarget = GetNearestObjectByTag("Critwall_Target", GetObjectByTag("IUZ_FIRE"), Random(6)+1);
        if (GetIsObjectValid(oTarget) == FALSE)
        {
            oTarget = GetObjectByTag("Critwall_Target");
        }
        AssignCommand(GetObjectByTag("IUZ_FIRE"), ActionCastSpellAtObject(SPELL_FIREBALL, oTarget,METAMAGIC_ANY, TRUE));
    }
    else
    // * turns the sound off for the area, replacing with normal city ambient
    if (GetLocalInt(GetModule(), "CRITWALLCOREOFF") == 0)
    {
        object oLoci = GetObjectByTag("IUZ_FIRE");


        AmbientSoundStop(GetArea(oLoci));
        AmbientSoundChangeDay(GetArea(oLoci),  12);
        AmbientSoundChangeNight(GetArea(oLoci),14);
        AmbientSoundPlay(GetArea(oLoci));
     //   AssignCommand(GetFirstPC(), SpeakString("SOUNDOFF"));
        // * turn off sound objects
        SoundObjectStop(GetNearestObjectByTag("BattleCriesGroup", oLoci));
        SoundObjectStop(GetNearestObjectByTag("BoomsDistant", oLoci));
        SoundObjectStop(GetNearestObjectByTag("BuildingCrumblings", oLoci));
        SoundObjectStop(GetNearestObjectByTag("OfficerCallsMenOutside", oLoci));
        SoundObjectStop(GetNearestObjectByTag("PainCriesMenOutside", oLoci));
        SoundObjectStop(GetNearestObjectByTag("PanicCriesGroup", oLoci));
        SoundObjectStop(GetNearestObjectByTag("ShrieksMenOutside", oLoci));

        // * Set ambient sounds levels to 30
        AmbientSoundSetDayVolume(GetArea(oLoci), 30);
        AmbientSoundSetNightVolume(GetArea(oLoci), 30);



        SetLocalInt(GetModule(), "CRITWALLCOREOFF", 10);
}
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

