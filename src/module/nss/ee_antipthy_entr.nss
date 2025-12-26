// OnEnter script for the triggers painted around the anitpathy doors for ToEE.


// Local variables used:
const string LV_DOOR = "My_Door";               // On the trigger; caches the associated door.
const string LV_PASS = "PassedSave_";           // On the door (and the door's destination), followed by an ObjectToString(); records if someone passed the save.
const string LV_FAIL = "TOEE_ANTIPATHY_FAILED"; // On a creature; set if any antipathy save was failed.
const string LV_RUN  = "TOEE_ANTIPATHY_RUNNING";// On a creature; set while the creature is retreating from a door.

// Makes the caller retreat from oFrom.
void Retreat(object oFrom);


void main()
{
    object oTarget = GetEnteringObject();

    // Make sure we have a door.
    object oDoor = GetLocalObject(OBJECT_SELF, LV_DOOR);
    if ( !GetIsObjectValid(oDoor) )
    {
        // Try to find our door.
        string sTag = GetSubString(GetTag(OBJECT_SELF), 8, 32);
        oDoor = GetNearestObjectByTag(sTag);
        if ( oDoor == OBJECT_INVALID )
        {
            // Nothing to do (ever again).
            DestroyObject(OBJECT_SELF); // Comment this out if the door can respawn.
            return;
        }
        // Remember this door.
        SetLocalObject(OBJECT_SELF, LV_DOOR, oDoor);
    }
    object oDest = GetTransitionTarget(oDoor);

    // Check to see if oTarget already saved against this door.
    if ( GetLocalInt(oDoor, LV_PASS + ObjectToString(oTarget))  ||
         GetLocalInt(oDest, LV_PASS + ObjectToString(oTarget)) )
        // Allow entrance.
        return;

    // Check to see if oTarget has not already failed a save against any door.
    if ( !GetLocalInt(oTarget, LV_FAIL) )
    {
        // Time to roll a save.
        if ( WillSave(oTarget, 20) )
        {
            // A little feedback (c.f. MySavingThrow() in nw_i0_spells).
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_WILL_SAVING_THROW_USE), oTarget);
            FloatingTextStringOnCreature("The silvery runes make you queasy.", oTarget, FALSE);
            // Record this and allow entrance.
            SetLocalInt(oDoor, LV_PASS + ObjectToString(oTarget), TRUE);
            SetLocalInt(oDest, LV_PASS + ObjectToString(oTarget), TRUE);
            return;
        }
        else
            // Record the failure, and continue with what's below.
            SetLocalInt(oTarget, LV_FAIL, TRUE);
    }

    // We would rather be someplace else.
    if ( GetIsPC(oTarget) )
        FloatingTextStringOnCreature("You feel like being somewhere else.", oTarget, FALSE);
    else
        FloatingTextStringOnCreature(GetName(oTarget) + " feels like being somewhere else.", oTarget, TRUE);
    AssignCommand(oTarget, Retreat(oDoor));
}


// Restores the commandability of oTarget if a local variable is still set.
void RestoreCommandable(object oTarget)
{
    // Only proceed if the local variable is still set.
    if ( GetLocalInt(oTarget, LV_RUN) )
    {
        // Clear the variable and make commandable.
        DeleteLocalInt(oTarget, LV_RUN);
        SetCommandable(TRUE, oTarget);
    }
}


// Makes the caller retreat from oFrom.
void Retreat(object oFrom)
{
    object oSelf = OBJECT_SELF;
    float fDistance = GetDistanceToObject(oFrom) + 1.5;

    // Just in case....
    int bCommandable = GetCommandable(oSelf)  ||  GetLocalInt(oSelf, LV_RUN);
    SetCommandable(TRUE, oSelf);
    ClearAllActions();

    // Go away!
    ActionMoveAwayFromObject(oFrom, FALSE, fDistance);
    // For some reason, PCs are moving further than the specified distance.
    // I don't see why, so I'll add an OnExit script to restore commandability
    // in addition to what is done below.

    // Not interruptable.
    if ( bCommandable )
    {
        // Primary method for restoring commandability -- tell OnExit to do it.
        SetLocalInt(oSelf, LV_RUN, TRUE);
        // Backup method for restoring commandability -- in case OnExit fails for some reason.
        ActionDoCommand(RestoreCommandable(oSelf));
    }
    SetCommandable(FALSE);
}
