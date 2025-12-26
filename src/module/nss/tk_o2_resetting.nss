// NOTE: Players leaving remains behind after destroying a chest are currently
//       not handled properly by this script. I'll need to do some testing later
//       to fix this. And it is possible the area cleanup will handle it for me.


//::///////////////////////////////////////////////
//:: Treasure Respawn Script
//:: tk_o2_resetting
//:://////////////////////////////////////////////
//:: Created By:   The Krit
//:: Created On:   September 2010
//:://////////////////////////////////////////////
/*
    OnOpen/OnDeath script for treasure containers.

    This script will allow a tresure container to
    reset after a specified period of time, and can
    be used in conjunction with a treasure-generating
    script.

    It can also be used OnDeath of placeables without
    inventory so that the placeable is restored later,
    but the documentation will assume inventory.
*/
//:://////////////////////////////////////////////
/*  BASIC USE:

    This script's primary purpose is to reset a placeable's inventory so that
    it can be looted by multiple PCs between server resets. It will also restore
    the placeable itself, if the placeable was destroyed. Many aspects of the
    placeable will be preserved (even if different on the placeable's blueprint),
    but see the limitations section below. To make this work, this script needs
    to be the handler for the OnOpen and OnDeath events. (Plot placeables can
    get away with just OnOpen as they cannot be destroyed.)

    Locks and traps are tricky to preserve as they would be overcome before
    the OnOpen event. To handle this, the placeable needs to be locked and/or
    trapped as desired, and local variables need to be set to tell this script
    whether or not to lock/trap when resetting. See the configuration section.
*/
//:://////////////////////////////////////////////
/*  CONFIGURATION:
    (local variables on the placeable; can be skipped in the most basic case)

    TK_TREASURE_TIME:
    The time between resets can be overridden for a particular placeable by
    setting the local integer TK_TREASURE_TIME on the placeable to the number
    of minutes between resets. (A variable amount of time might get added -- or
    even subtracted -- to this to discourage people from camping a spot. We'll
    see how things go in practice.)

    TK_TREASURE_SCRIPT:
    This script works with both placed and generated treasure. To use a
    treasure-generating script (or any other script that should be run OnOpen
    and OnDeath, for that matter), put the name of that script in the local
    string TK_TREASURE_SCRIPT on the placeable.

    TK_TREASURE_DOONCE_FLAG:
    Most treasure-generating scripts use a local integer to ensure that
    treasure is not generated twice. Since we want treasure to be generated
    twice, this integer needs to be reset when the chest's inventory is.
    This script knows of the two local integers used by the nw_o2_* scripts
    and the one used by the x0_o2_* ones; if you use a different script, you
    probably need to specify a different flag to reset -- put the name of the
    local integer in the local string TK_TREASURE_DOONCE_FLAG on the placeable.

    TK_TREASURE_LOCKED:
    To (re-)lock the container when it is reset, set the local integer
    TK_TREASURE_LOCKED on the placeable to a nonzero value.

    TK_TREASURE_TRAPPED:
    To (re-)trap the container when it is reset, set the local integer
    TK_TREASURE_TRAPPED on the placeable to a nonzero value.

    TK_TREASURE_DISARM_SCRIPT:
    If the trap is supposed to have a custom OnTrapDisarmed script, put the name
    of that script in the local string TK_TREASURE_DISARM_SCRIPT on the placeable.

    TK_TREASURE_TRIGGER_SCRIPT:
    If the trap is supposed to have a custom OnTrapTriggered script, put the name
    of that script in the local string TK_TREASURE_TRIGGER_SCRIPT on the placeable.
*/
//:://////////////////////////////////////////////
/*  LIMITATIONS:

    If a chest is destroyed, the reset needs to be accomplished by creating
    a new chest from the original chest's blueprint. While many aspects of
    the chest can be preserved, there are a few that cannot. The properties
    of the new chest that will come from the blueprint (if the original chest
    is destroyed) include the following:

        * appearance
        * event handlers
        * "has inventory" flag
        * hit points

    In addition to the above that cannot be preserved due to scripting
    limitations, there are some properties that can be awkward to preserve.
    In particular, preserving arbitrary local variables would be quite
    awkward, on both the scripting and configuration sides. So the only
    ones I will preserve are the locals used by this script; any other
    local variables that need to be preserved will have to be on the
    blueprint.

    The above limitations apply only if the original chest is destroyed.
    Flagging a placeable as undestroyable (plot) removes these considerations.


    Traps and locks can also be tricky to preserve, as they would be
    overcome by the time the OnOpen event fires. In addition, since the
    original chest will be re-used if it is not destroyed, defining these
    on the blueprint is insufficient. So these can be defined for the
    reset via local variables, as described above in the configuration
    section. (That is, the original chest would need to be locked *and*
    have the appropriate local variable set in order to be consistently
    locked.)


    One last limitation: bags containing items will not be preserved with
    the rest of the placeable's inventory. This could be changed, but it
    would involve more overhead, and is this even an issue -- can you create
    a filled bag through the Toolset?


    I think all other aspects of the placeable will be preserved after a
    reset (meaning that you can change them on the placed placeable without
    altering the blueprint), but I quite possibly might have overlooked
    something. (To reassure some people: I did not overlook name, description,
    and tag -- these three are among the longish list of preserved properties.)
*/
//:://////////////////////////////////////////////


// Default time between resets (in minutes).
const int DEFAULT_TIME = 256;   // Not a multiple of 60 to make it seem more randomish.

// Local variable names.
const string LV_SCRIPT = "TK_TREASURE_SCRIPT";
const string LV_FLAG   = "TK_TREASURE_DOONCE_FLAG";
const string LV_TIME   = "TK_TREASURE_TIME";
const string LV_LOCK   = "TK_TREASURE_LOCKED";
const string LV_TRAP   = "TK_TREASURE_TRAPPED";
const string LV_TRAP_DISARM  = "TK_TREASURE_DISARM_SCRIPT";
const string LV_TRAP_TRIGGER = "TK_TREASURE_TRIGGER_SCRIPT";

const string LV_RECORD = "TK_TREASURE_RESPAWNER";
const string LV_RANDOM = "TK_TREASURE_RANDOM_FACTOR";   // On the area.


// Records the current state of oChest so it can be reset later.
object RecordContainer(object oChest);
// Restores oChest based on oRecord, the record of the chest's initial state.
void RestoreContainer(object oChest, object oRecord, string sResRef, string sTag, int nTrapType, float fRandom);


// ---------------------------------------
void main()
{
    object oChest  = OBJECT_SELF;

    // Only continue if we are not waiting on a reset.
    if ( GetIsObjectValid(GetLocalObject(oChest, LV_RECORD)) )
        return;

    // Record the chest's settings and placed contents.
    string sResRef = GetResRef(oChest);
    string sTag    = GetTag(oChest);
    object oRecord = RecordContainer(oChest);
    SetLocalObject(oChest, LV_RECORD, oRecord);

    // How long until we should reset?
    int nMinutes = GetLocalInt(oChest, LV_TIME);
    if ( nMinutes <= 0 )
        nMinutes = DEFAULT_TIME;
    // Randomization to make it more difficult for players to predict when a reset will occur.
    // (Cached in a local to make the resets within an area more consistent.)
    float fRandom = GetLocalFloat(GetArea(oChest), LV_RANDOM);
    if ( fRandom == 0.0 )
    {
        fRandom = IntToFloat(90 + Random(26)) / 100.0;      // 90% to 115% of the nominal time.
        SetLocalFloat(GetArea(oChest), LV_RANDOM, fRandom); // (About an hour variability for 256 minutes.)
    }
    // Schedule a reset.
    int nTrapType = GetTrapBaseType(oChest);
    AssignCommand(oRecord, DelayCommand(TurnsToSeconds(nMinutes) * fRandom,
        RestoreContainer(oChest, oRecord, sResRef, sTag, nTrapType, fRandom)));

    // Generate variable treasure, if any.
    string sScript = GetLocalString(oChest, LV_SCRIPT);
    if ( sScript != "" )
        ExecuteScript(sScript, oChest);
}


// ---------------------------------------
// Copies what settings we can from one placeable to another.
void CopySettings(object oTo, object oFrom);
void CopySettings(object oTo, object oFrom)
{
    // Fairly straight-forward for the most part.
    SetDescription         (oTo, GetDescription         (oFrom));
    SetFortitudeSavingThrow(oTo, GetFortitudeSavingThrow(oFrom));
    SetKeyRequiredFeedback (oTo, GetKeyRequiredFeedback (oFrom));
    SetLockKeyRequired     (oTo, GetLockKeyRequired     (oFrom));
    SetLockKeyTag          (oTo, GetLockKeyTag          (oFrom));
    SetLockLockable        (oTo, GetLockLockable        (oFrom));
    SetLockLockDC          (oTo, GetLockLockDC          (oFrom));
    SetLockUnlockDC        (oTo, GetLockUnlockDC        (oFrom));
    SetName                (oTo, GetName                (oFrom));
    SetReflexSavingThrow   (oTo, GetReflexSavingThrow   (oFrom));
    SetTrapDetectable      (oTo, GetTrapDetectable      (oFrom));
    SetTrapDetectDC        (oTo, GetTrapDetectDC        (oFrom));
    SetTrapDisarmable      (oTo, GetTrapDisarmable      (oFrom));
    SetTrapDisarmDC        (oTo, GetTrapDisarmDC        (oFrom));
    SetTrapKeyTag          (oTo, GetTrapKeyTag          (oFrom));
    SetTrapOneShot         (oTo, GetTrapOneShot         (oFrom));
    SetTrapRecoverable     (oTo, GetTrapRecoverable     (oFrom));
    SetWillSavingThrow     (oTo, GetWillSavingThrow     (oFrom));

    // Heh. SetHardness has its parameters in the reverse order.
    SetHardness(GetHardness(oFrom), oTo);

    // Portraits require a little care to transfer properly.
    if ( GetPortraitId(oFrom) == PORTRAIT_INVALID )
        SetPortraitResRef(oTo, GetPortraitResRef(oFrom));
    else
        SetPortraitId(oTo, GetPortraitId(oFrom));
}


// ---------------------------------------
// Destroys everything in the the inventory of oTarget.
void EmptyInventory(object oTarget);
void EmptyInventory(object oTarget)
{
    // Safety check 1:
    if ( !GetHasInventory(oTarget) )
        return;

    // Loop through the inventory.
    object oItem = GetFirstItemInInventory(oTarget);
    while ( oItem != OBJECT_INVALID )
    {
        // Destroy everything.
        DestroyObject(oItem);
        oItem = GetNextItemInInventory(oTarget);
    }
}


// ---------------------------------------
// Copies the inventory from one placeable to another.
// Does not handle bags containing items as those should be rare (impossible?),
// and doing so would involve additional overhead.
void CopyInventory(object oTo, object oFrom);
void CopyInventory(object oTo, object oFrom)
{
    // Safety check:
    if ( !GetHasInventory(oTo)  ||  !GetHasInventory(oFrom) )
        return;

    // Loop through the source inventory.
    object oItem = GetFirstItemInInventory(oFrom);
    while ( oItem != OBJECT_INVALID )
    {
        // Copy it.
        CopyItem(oItem, oTo, TRUE);
        oItem = GetNextItemInInventory(oFrom);
    }
}


// ---------------------------------------
// Copies the local string sVarName from oFrom to oTo. If the string might be
// unset (value ""), the local is deleted from oTo instead (to conserve memory).
void CopyLocalString(object oTo, object oFrom, string sVarName);
void CopyLocalString(object oTo, object oFrom, string sVarName)
{
    string sValue = GetLocalString(oFrom, sVarName);

    if ( sValue == "" )
        DeleteLocalString(oTo, sVarName);
    else
        SetLocalString(oTo, sVarName, sValue);
}


// ---------------------------------------
// Copies the local integer sVarName from oFrom to oTo. If the integer might be
// unset (value 0), the local is deleted from oTo instead (to conserve memory).
void CopyLocalInt(object oTo, object oFrom, string sVarName);
void CopyLocalInt(object oTo, object oFrom, string sVarName)
{
    int nValue = GetLocalInt(oFrom, sVarName);

    if ( nValue == 0 )
        DeleteLocalInt(oTo, sVarName);
    else
        SetLocalInt(oTo, sVarName, nValue);
}


// ---------------------------------------
// Copies some local variables from one placeable to another.
void CopyVars(object oTo, object oFrom);
void CopyVars(object oTo, object oFrom)
{
    CopyLocalString(oTo, oFrom, LV_SCRIPT);
    CopyLocalString(oTo, oFrom, LV_FLAG);
    CopyLocalInt   (oTo, oFrom, LV_TIME);
    CopyLocalInt   (oTo, oFrom, LV_LOCK);
    CopyLocalInt   (oTo, oFrom, LV_TRAP);
    CopyLocalString(oTo, oFrom, LV_TRAP_DISARM);
    CopyLocalString(oTo, oFrom, LV_TRAP_TRIGGER);
}


// ---------------------------------------
// Restores the locked status of oTarget.
// The various local variables must be copied to oTarget first!
void RestoreLocked(object oTarget);
void RestoreLocked(object oTarget)
{
    SetLocked(oTarget, GetLocalInt(oTarget, LV_LOCK));
}


// ---------------------------------------
// Restores the trapped status of oTarget with a target of type nType.
// The various local variables must be copied to oTarget first!
// Settings should be copied after this to make sure the trap's settings are right.
void RestoreTrap(object oTarget, int nType);
void RestoreTrap(object oTarget, int nType)
{
    // First we need to get rid of any existing trap.
    if ( GetIsTrapped(oTarget) )
        SetTrapDisabled(oTarget);

    if ( GetLocalInt(oTarget, LV_TRAP) )
        // Restore the trap.
        // Other settings should be restored later when all settings are copied.
        CreateTrapOnObject(nType, oTarget, STANDARD_FACTION_HOSTILE,
                           GetLocalString(oTarget, LV_TRAP_DISARM),
                           GetLocalString(oTarget, LV_TRAP_TRIGGER));
}


// ---------------------------------------
// Records the current state of oChest so it can be reset later.
object RecordContainer(object oChest)
{
    // Create the invisible object to store oChest's data.
    object oRecord = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_corpse",
                        GetLocation(oChest), FALSE, "TK_TREASURE_RECORD");
    EmptyInventory(oRecord);
    // Configure the object so it is truly invisible.
    SetUseableFlag(oRecord, FALSE);
    SetPlotFlag(oRecord, TRUE); // Just in case....

    // Copy the chest.
    CopyInventory(oRecord, oChest);
    CopySettings(oRecord, oChest);
    CopyVars(oRecord, oChest);

    return oRecord;
}


// ---------------------------------------
// Restores oChest based on oRecord, the record of the chest's initial state, part 2.
void RestoreContainer2(object oChest, object oRecord, int nTrapType, float fRandom);
void RestoreContainer2(object oChest, object oRecord, int nTrapType, float fRandom)
{
    // Restore the inventory.
    CopyInventory(oChest, oRecord);

    // Retore the original chest properties.
    CopyVars(oChest, oRecord);
    // Locks and traps must be restored after the local variables.
    RestoreLocked(oChest);
    RestoreTrap(oChest, nTrapType);
    // Settings must be restored after the trap.
    CopySettings(oChest, oRecord);


    // Clean up after ourselves.
    EmptyInventory(oRecord);
    DestroyObject(oRecord, 0.1);
    // Delete the cached random factor if it has not been reset yet.
    // (Might be not quite right 4% of the time if an area is too heavily
    // traveled, but probably much less than that. Probably acceptable.)
    if ( GetLocalFloat(GetModule(), LV_RANDOM) == fRandom )
        DeleteLocalFloat(GetModule(), LV_RANDOM);
}


// ---------------------------------------
// Restores oChest based on oRecord, the record of the chest's initial state.
void RestoreContainer(object oChest, object oRecord, string sResRef, string sTag, int nTrapType, float fRandom)
{
    // Only fire when the area is empty of player characters.
    object oPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC);
    if ( oPC != OBJECT_INVALID )
    {
        // Give whoever is in the area time to move on. Check every minute?
        DelayCommand(60.0, RestoreContainer(oChest, oRecord, sResRef, sTag, nTrapType, fRandom));
        return;
    }

    if ( !GetIsObjectValid(oChest) )
    {
        // Recreate the chest.
        oChest = CreateObject(OBJECT_TYPE_PLACEABLE, sResRef, GetLocation(oRecord), FALSE, sTag);
    }
    else
    {
        // Reset the treasure-generating flags.
        string sFlag = GetLocalString(oChest, LV_FLAG);
        if ( sFlag != "" )
            DeleteLocalInt(oChest, sFlag);
        // These are for the default nw_o2_* treasure scripts.
        DeleteLocalInt(oChest, "NW_L_OPENONCE");
        DeleteLocalInt(oChest, "NW_DO_ONCE");
        // This is for the default x0_o2_* treasure scripts.
        DeleteLocalInt(oChest, "X0_TREASURE_HAS_BEEN_GENERATED");
        // And of course, our own flag.
        DeleteLocalObject(oChest, LV_RECORD);
    }

    // Empty the inventory before restoring everything.
    // If we take a break from the execution after this, the
    // new inventory should not have the gaps from where the old
    // inventory was placed.
    EmptyInventory(oChest);
    AssignCommand(OBJECT_SELF, RestoreContainer2(oChest, oRecord, nTrapType, fRandom));
}

