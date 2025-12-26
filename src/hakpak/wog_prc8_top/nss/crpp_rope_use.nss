// OnUsed event handler for the rope drop placeable; handles climbing up the rope.

#include "crp_inc_rope"
#include "x3_inc_horse"

// Initiates climbing a rope (in response to being clicked while at the right stage).
void BeginClimb(object oUser, object oRope, int nControlCount);
// Calculates the current climbing stage, as a ROPE_STAGE_* constant.
//   _STARTING == not started yet
//   _INFORMED == player received DC and modifier info
//   _CLIMBING == player is climbing
//   _RECOVER == player is recovering from a failed attempt
// The apparently extra parameters allow the stage to reset if things changed.
int GetClimbStage(object oClimber, object oRope, int nClimbMod);
// Returns the creature currently climbing the rope, if it is not oUser.
// If this object is valid, then someone else is climbing the rope.
object GetOtherClimber(object oRope, object oUser);
// Moves a player from stage 0 to stage 1 by reporting how difficult the climb is.
void GiveDifficultyFeedback(object oUser, object oRope, int nClimbDC, int nClimbMod, int nControlCount);
// Lets the player know they are still recovering from their last climb.
void StillRecovering(object oUser, int nControlCount);


void main()
{
    object oRope = OBJECT_SELF;
    object oUser = GetLastUsedBy();

    // Cannot climb while mounted.
    if ( HorseGetIsMounted(oUser) ) {
        FloatingTextStringOnCreature("You cannot climb while mounted.", oUser, FALSE);
        return;
    }

    // Cannot climb while encumbered.
    if ( GetIsEncumbered(oUser) ) {
        FloatingTextStringOnCreature("You cannot climb while encumbered.", oUser, FALSE);
        return;
    }

    // Get some information about the climb.
    // (This is done here to ensure uniform calculation and because the info
    // might be needed multiple times.)
    int nClimbDC = RopeClimbDC(oRope);
    int nClimbMod = RopeClimbModifier(oUser);
    int nControlCount = GetLocalInt(oUser, ROPE_LV_CONTROL);

    // Determine what to do next.
    switch ( GetClimbStage(oUser, oRope, nClimbMod) )
    {
        case ROPE_STAGE_STARTING:
            // Note that the control count gets incremented here.
            GiveDifficultyFeedback(oUser, oRope, nClimbDC, nClimbMod, ++nControlCount);
            break;

        case ROPE_STAGE_INFORMED:
            BeginClimb(oUser, oRope, nControlCount);
            break;

        // No case ROPE_STAGE_CLIMBING, as it should not be possible to trigger
        // this script in the middle of climbing.

        case ROPE_STAGE_RECOVER:
            StillRecovering(oUser, nControlCount);
            break;

        default: // Should not happen; provide feedback if it does.
            FloatingTextStringOnCreature(
                "Sorry, the rope scripts have gotten confused. " +
                "Please contact a server admin or honoray scripter of the realm.",
                oUser, FALSE);
            // Reset the stage so play can continue.
            DeleteStage(oUser, ROPE_STAGE_INVALID, nControlCount);
            break;
    }
}


// -----------------------------------------------------------------------------


// Initiates climbing a rope (in response to being clicked while at the right stage).
void BeginClimb(object oUser, object oRope, int nControlCount)
{
    // Only one person can be climbing at a time.
    object oOtherClimber = GetOtherClimber(oRope, oUser);
    if ( GetIsObjectValid(oOtherClimber) ) {
        FloatingTextStringOnCreature(
            GetName(oOtherClimber) + " is already climbing. " +
            (GetGender(oOtherClimber) == GENDER_FEMALE ?
                "Wait until she is done." :
                "Wait until he is done."),
            oUser, FALSE);
        return;
    }

    // Mark the user as the current climber.
    SetLocalObject(oRope, ROPE_LV_CLIMBER, oUser);
    // Update variables on the climber.
    SetLocalInt(oUser, ROPE_LV_CONTROL, nControlCount);
    SetLocalInt(oUser, ROPE_LV_STAGE, ROPE_STAGE_CLIMBING);

    // Prevent horses from following.
    HorseHitchHorses(OBJECT_INVALID, oUser, GetLocation(oUser));

    // Note that we will let the cutscene re-calculate the modifier, in case
    // the modifier changes when items are unequipped.
    AssignCommand(oUser, DoClimbCutsceneWithEncumbranceCheck(oRope));
}


// Calculates the current climbing stage, as a ROPE_STAGE_* constant.
//   _STARTING == not started yet
//   _INFORMED == player received DC and modifier info
//   _CLIMBING == player is climbing
//   _RECOVER == player is recovering from a failed attempt
// The apparently extra parameters allow the stage to reset if things changed.
int GetClimbStage(object oClimber, object oRope, int nClimbMod)
{
    int nStage = GetLocalInt(oClimber, ROPE_LV_STAGE);

    // We sometimes reset stage INFORMED to stage STARTING.
    if ( nStage == ROPE_STAGE_INFORMED ) {
        if ( oRope != GetLocalObject(oClimber, ROPE_LV_TARGET) )
            nStage = ROPE_STAGE_STARTING;
        else if ( nClimbMod != GetLocalInt(oClimber, ROPE_LV_MODIFIER) )
            nStage = ROPE_STAGE_STARTING;
    }
    return nStage;
}


// Returns the creature currently climbing the rope, if it is not oUser.
// If this object is valid, then someone else is climbing the rope.
object GetOtherClimber(object oRope, object oUser)
{
    object oClimber = GetLocalObject(oRope, ROPE_LV_CLIMBER);
    return (oClimber == oUser) ? OBJECT_INVALID : oClimber;
}


// Moves a player from stage 0 to stage 1 by reporting how difficult the climb is.
void GiveDifficultyFeedback(object oUser, object oRope, int nClimbDC, int nClimbMod, int nControlCount)
{
    FloatingTextStringOnCreature(
        "The climb DC is " + IntToString(nClimbDC) +
        ", and your climb modifier is " + ModToString(nClimbMod) + ".",
        oUser, FALSE);

    if ( GetIsObjectValid(GetOtherClimber(oRope, oUser)) )
        FloatingTextStringOnCreature(
            "Someone is already climbing. Click again when the way is clear to climb.",
            oUser, FALSE);
    else
        FloatingTextStringOnCreature("Click again to climb.", oUser, FALSE);

    // Record that this info has been given.
    SetLocalInt(oUser, ROPE_LV_CONTROL, nControlCount);
    SetLocalInt(oUser, ROPE_LV_MODIFIER, nClimbMod);
    SetLocalInt(oUser, ROPE_LV_STAGE, ROPE_STAGE_INFORMED);
    SetLocalObject(oUser, ROPE_LV_TARGET, oRope);
    // Schedule a cleanup.
    DelayCommand(ROPE_INFORMATION_TIME,
        DeleteStage(oUser, ROPE_STAGE_INFORMED, nControlCount));
}


// Lets the player know they are still recovering from their last climb.
void StillRecovering(object oUser, int nControlCount)
{
    FloatingTextStringOnCreature(
        "You must recoup some strength before attempting the climb again.",
        oUser, FALSE);
    // Safety measure in case someone somehow manages to get their stage stuck:
    DelayCommand(ROPE_RECOVERY_TIME,
        DeleteStage(oUser, ROPE_STAGE_RECOVER, nControlCount));
}

