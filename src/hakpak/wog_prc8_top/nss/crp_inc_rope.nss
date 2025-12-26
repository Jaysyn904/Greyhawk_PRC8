// Include file with some functions for using C.R.A.P. ropes.
// These might be useful if people want to make some custom ropes.
// This file is not in the CEP distribution of C.R.A.P. scripts.
// Updated: 2017


#include "colors_inc"
#include "prc_inc_racial"

// -----------------------------------------------------------------------------
// Constants
// -----------------------------------------------------------------------------


// The furthest a pit or pit edge can be from an activated rope.
// Some sort of limit seems appropriate in order to discourage players from
// trying their ropes in random locations to discover pits/pit edges.
// On the other hand, this should be large enough so that it is not a chore for
// players to maneuver into range.
const float ROPE_MAX_RANGE = 20.0; // 2 tiles.
// The greatest difference in vertical position allowed when finding a PIT or
// PIT_EDGE to target. This is what prevents players from dropping a rope down
// a cliff edge when they are standing at the bottom.
const float ROPE_MAX_Z_DIFF = 1.0;

// Distances used by the animation of climbing up a rope. These will be scaled
// based on the climber's gender and race.
const float ROPE_CLIMBTOP_ANIM_DISTANCE = 1.135;
const float ROPE_CLIMBBOTTOM_ANIM_DISTANCE = 0.20;
// How close is too close to the top of a rope when someone is climbing up.
const float ROPE_EDGESQUATTER_DISTANCE = 0.5;

// The recovery time required after failing to climb up a rope.
const float ROPE_RECOVERY_TIME = 12.0;
// The time after which we assume the player has forgotten the climbing info.
const float ROPE_INFORMATION_TIME = 18.0;
// An animation constant that is used more than once:
const float ROPE_ANIM_CLIMBUP_DURATION = 4.2;


// Animations used
//const int ANIMATION_LOOPING_SPIKE_LOW = ANIMATION_LOOPING_CUSTOM4; // Hammering a spike into the ground.
const int ANIMATION_LOOPING_SPIKE_LOW = ANIMATION_LOOPING_GET_LOW; // The custom animation does not look right.
const int ANIMATION_LOOPING_CLIMBUP   = ANIMATION_LOOPING_CUSTOM6; // Climb up over a pit's edge.
const int ANIMATION_LOOPING_CLIMBDOWN = ANIMATION_LOOPING_CUSTOM7; // Climb down a pit's edge.
const int ANIMATION_LOOPING_CLIMBROPE = ANIMATION_LOOPING_CUSTOM8; // Climb up a rope.


// Local variables used.
const string ROPE_LV_GRAP_NAME   = "ROPE_GRAPPLING_NAME";   // Name to be given to the grappling rope a grappling hook creates.
const string ROPE_LV_GRAP_RESREF = "ROPE_GRAPPLING_RESREF"; // ResRef of the grappling rope a rope item should transform into.
const string ROPE_LV_HOOK_RESREF = "ROPE_HOOK_RESREF";      // ResRef of the grappling hook an item was created with.
const string ROPE_LV_ITEM_RESREF = "ROPE_ITEM_RESREF";      // ResRef of the rope item a placeable came from.
const string ROPE_LV_ROPE_RESREF = "ROPE_ROPE_RESREF";      // ResRef of the rope an item was created with.

const string ROPE_LV_THROW_MOD = "ROPE_THROW_MODIFIER";     // Modifier added to throw attempts or DC.
const string ROPE_LV_CLIMB_MOD = "ROPE_CLIMB_MODIFIER";     // Modifier added to climb attempts or DC.

const string ROPE_LV_LINK = "ROPE_LINK";            // Implements the link between rope placeables.

// The following local variables are cleared after a climb (up) attempt.
// In addition, the stage is set to 2 for ROPE_RECOVERY_TIME seconds after a failed attempt.
const string ROPE_LV_CLIMBER   = "ROPE_CLIMBER";       // Tracks who is currently climbing a rope placeable. (On the placeable.)
const string ROPE_LV_CONTROL   = "ROPE_DELAY_CONTROL"; // A counter that gets incremented when delayed cleanup should be aborted. (On the climber.)
const string ROPE_LV_MODIFIER  = "ROPE_CLIMB_MOD";     // Tracks the most recently reported climbing modifier. (On the climber.)
const string ROPE_LV_STAGE     = "ROPE_CLIMB_STAGE";   // Tracks the stage of a climber (finding the DC, ready to climb, just fell). (On the climber.)
const string ROPE_LV_TARGET    = "ROPE_CLIMB_TARGET";  // Tracks which rope was most recently targeted for climbing. (On the climber.)


// Constants (bit flags) used for AttachHook()'s last parameter.
const int ROPE_VALIDATE_NONE = 0x00; // Assume both hook and rope are valid.
const int ROPE_VALIDATE_ROPE = 0x01; // Assume hook is valid; check rope.
const int ROPE_VALIDATE_HOOK = 0x02; // Assume rope is valid; check hook.
const int ROPE_VALIDATE_BOTH = 0x03; // Check both hook and rope.
// The default is to validate the rope (only) because
// 1) a targeted item should be validated,
// 2) the activated item can be assumed to be valid since it called the script, and
// 3) the default blueprints allow the hook to target the rope, but not vice versa.

// The stages of climbing.
const int ROPE_STAGE_STARTING = 0;
const int ROPE_STAGE_INFORMED = 1;
const int ROPE_STAGE_CLIMBING = 2;
const int ROPE_STAGE_RECOVER  = 3;
const int ROPE_STAGE_INVALID  = -1;

// A value to indicate that a modifier or DC has not been calculated.
const int ROPE_INT_INVALID = -2147483648; // Most negative representable value.


// -----------------------------------------------------------------------------
// Prototypes
// -----------------------------------------------------------------------------


// Creates a grappling rope item, in the inventory of oRecipient, from oRope and oHook.
// Returns the resulting item.
// Returns OBJECT_INVALID if the item could not be created for some reason.
//
// nValidate should be a ROPE_VALIDATE_* constant to indicate which of the hook
// and rope items should be checked that they are in fact the expected type of
// item. Ropes pass this check if their tag is "crpi_rope" or if they have a
// local string named ROPE_GRAPPLING_RESREF set. Hooks pass this check if they
// have "_graphook" in their tag.
object AttachHook(object oRope, object oHook, object oRecipient=OBJECT_SELF, int nValidate=ROPE_VALIDATE_ROPE);

// Removes the tracking of climbing, if the climbing of oRope has not progressed.
// While support is in this file, the implementation is really in crpp_rope_use.
void DeleteStage(object oClimber, int nStage, int nControlCount);

// Creates a grappling hook and rope items, in the inventory of oRecipient, from
// the grappling rope oRope.
// Returns the resulting rope if nReturn is 1 (the default).
// Returns the resulting hook if nReturn is 2.
// Returns OBJECT_INVALID if the specified item could not be created for some reason.
object DetachHook(object oRope, object oRecipient=OBJECT_SELF, int nReturn=1);

// Causes the caller to go through a cutscene depicting climbing oRope, with
// success dependent on a d20 die roll + nModifier being at least nDC.
// If the DC and/or modifier is not provided, the standard will be used.
// The bCheckEncumbered parameter should not be used outside DoClimbCutsceneWithEncumbranceCheck().
void DoClimbCutscene(object oRope, int nDC = ROPE_INT_INVALID, int nModifier = ROPE_INT_INVALID, int bCheckEncumbered = FALSE);

// Causes the caller to go through a cutscene depicting climbing oRope, with
// the standard DC and modifier. Also includes an encumbrance check.
// (This is basically a wrapper for DoClimbCutscene() that takes care of
// calculating the DC and modifier.)
// It is recommended that any items in the hands be unequipped before this is
// called, on the off chance that those items would modify the calculated climb
// modifier or affect encumbrance even though they will be unequipped for the climb.
void DoClimbCutsceneWithEncumbranceCheck(object oRope, int nDC = ROPE_INT_INVALID, int nModifier = ROPE_INT_INVALID);

// The caller will animate climbing down, then will jump to the other end of
// the rope whose top placeable is oRopeTop.
void EnterPit(object oRopeTop);

// Converts the rope placeable oRopeTop (and its linked placeable) into a
// rope item in oRecipient's inventory.
// Wrapper for GetRope() that is suitable, e.g., for ActionDoCommand().
void GatherRope(object oRopeTop, object oRecipient=OBJECT_SELF);

// Converts the rope placeable oRopeTop (and its linked placeable) into a
// rope item in oRecipient's inventory.
// Returns the resulting item.
// Returns OBJECT_INVALID if the item could not be created for some reason.
object GetRope(object oRopeTop, object oRecipient=OBJECT_SELF);

// Looks for (and returns) the closest object to lTarget, in sight of oSource,
// with a tag of either "PIT" or "PIT_EDGE".
object GetNearestGrapplingTarget(location lTarget, object oSource);

// Looks for (and returns) the closest object to lTarget, in sight of oSource,
// with a tag of "PIT".
object GetNearestPitTarget(location lTarget, object oSource);

// Sets the necessary local variables on the two rope placeables that represent
// a rope transition.
// oTop and oDrop are the two placeables.
// oRope is the rope item being used to create this transition.
void InitRopeTransition(object oTop, object oDrop, object oRope);

// Creates the rope transition defined by oTarget, using the item oRope.
// sTopResRef specifies (as a ResRef) which of the top placeables gets used.
// oLowerer is assumed to be in position (near the top of the transition).
// sDropResRef specifies (as a ResRef) the bottom (drop) placeable to use.
void LowerRope(object oRope, object oTarget, string sTopResRef="crpp_ropebundle", object oLowerer=OBJECT_SELF, string sDropResRef="crpp_ropedrop");

// Moves all too-close creatures (the "edge squatters") away from where oClimber
// will appear after climbing oRope.
void MoveEdgeSquatters(object oRope, object oClimber);

// Creates the rope transition defined by oTarget, using the item oRope.
// sTopResRef specifies (as a ResRef) which of the top placeables gets used.
// sDropResRef specifies (as a ResRef) the bottom (drop) placeable to use.
// This version is for a rope going up from oTarget.
void RaiseRope(object oRope, object oTarget, string sTopResRef="crpp_graphook", string sDropResRef="crpp_ropedrop");

// Calculates the DC for climbing oRope.
// The rope can modify the standard DC (10) by means of a local integer named
// ROPE_CLIMB_MODIFIER (which is the value of the symbolic constant
// ROPE_LV_CLIMB_MOD). This custom modifier is added to the DC.
int RopeClimbDC(object oRope);

// Calculates oClimber's modifier to the die roll when climbing a rope.
// The climber can have a custom modifier by means of a local integer named
// ROPE_CLIMB_MODIFIER (which is the value of the symbolic constant
// ROPE_LV_CLIMB_MOD). This custom modifier is added to the other modifiers.
int RopeClimbModifier(object oClimber);

// Performs a check to see if a thrown rope (oRope) hits its target (oTarget).
// The rope can modify the roll, and the target can modify the DC, through
// local variables on them. The thrower can also receive a modifier through
// a local variable. (Gloves of throwing?) All of these local variables are
// integers named ROPE_THROW_MODIFIER.
int RopeThrowCheck(object oRope, object oTarget, object oThrower=OBJECT_SELF);


// -----------------------------------------------------------------------------
// Utilities
// These functions are not specific to ropes, but were useful to have around.
// -----------------------------------------------------------------------------


// Performs a non-standard "skill" check for oPC.
// This produces a reasonable simulation of a skill check message to oPC, with
// sSkill being the name of the "skill", nMod being what gets added to the
// die roll, and nDC being the DC to meet or beat.
// Returns FALSE if the check fails.
int FakeSkillCheck(object oPC, string sSkill, int nMod, int nDC);
int FakeSkillCheck(object oPC, string sSkill, int nMod, int nDC)
{
    int nRoll = d20();
    int bSuccess = nRoll + nMod >= nDC;

    SendMessageToPC(oPC, GetNamePCColor(oPC) + ColorTokenSkillCheck() + " : " +
        sSkill + " : *" + GetStringByStrRef(bSuccess ? 5352 : 5353 ) + // "success" or "failure"
        "* : (" + IntToString(nRoll) + " + " + IntToString(nMod) + " = " +
        IntToString(nRoll + nMod) + " vs. DC: " + IntToString(nDC) + ")" +
        ColorTokenEnd());

    return bSuccess;
}


// Returns a location that is fDistance away from lSource and faces lSource.
// The direction from lSource to the returned location will be fAngle.
// If bRelative is FALSE, then this direction is measured counterclockwise from
// due east; otherwise it is measured counterclockwise from lSource's facing.
// The default parameters produce a location in front of lSource.
location GenerateFacingLocation(location lSource, float fDistance, float fAngle=0.0, int bRelative=TRUE);
location GenerateFacingLocation(location lSource, float fDistance, float fAngle=0.0, int bRelative=TRUE)
{
    // Convert relative angles to absolute.
    if ( bRelative )
        fAngle += GetFacingFromLocation(lSource);

    return Location(GetAreaFromLocation(lSource),
                    GetPositionFromLocation(lSource) +
                        Vector(fDistance*cos(fAngle), fDistance*sin(fAngle)),
                    fAngle + 180.0);
}


// Returns a location that is fDistance away from lSource and faces away from lSource.
// The direction from lSource to the returned location will be fAngle.
// If bRelative is FALSE, then this direction is measured counterclockwise from
// due east; otherwise it is measured counterclockwise from lSource's facing.
// The default parameters produce a location in front of lSource.
location GenerateAwayLocation(location lSource, float fDistance, float fAngle=0.0, int bRelative=TRUE);
location GenerateAwayLocation(location lSource, float fDistance, float fAngle=0.0, int bRelative=TRUE)
{
    // Convert relative angles to absolute.
    if ( bRelative )
        fAngle += GetFacingFromLocation(lSource);

    return Location(GetAreaFromLocation(lSource),
                    GetPositionFromLocation(lSource) +
                        Vector(fDistance*cos(fAngle), fDistance*sin(fAngle)),
                    fAngle);
}


// Returns a distance scaling factor based on gender and race.
// Useful for getting some animations located properly.
// (Probably handles polymorphs poorly.)
float GetABAScaling(object oCreature);
float GetABAScaling(object oCreature)
{
    // A basic lookup table based on gender then race.
    // I think these values are not quite right, but other than changing
    // the default from the half-orc value to the human value (which should
    // only affect half-elves who were not listed for some reason), I decided
    // to leave these numbers as provided by C.R.A.P. via CEP. (I'm not sure I
    // figured out from where these numbers are supposed to come, so let's not
    // mess things up with good intentions.)

    if ( GetGender(oCreature) == GENDER_MALE )
        switch ( MyPRCGetRacialType(oCreature) )
        {
            case RACIAL_TYPE_DWARF:     return 0.68;
            case RACIAL_TYPE_ELF:       return 0.895;
            case RACIAL_TYPE_GNOME:     return 0.63;
            case RACIAL_TYPE_HALFLING:  return 0.65;
            case RACIAL_TYPE_HALFORC:   return 1.03;
            // Human/half-elf will be the default value.
            case RACIAL_TYPE_HALFELF:
            case RACIAL_TYPE_HUMAN:
            default:                    return 1.00;
        }
    else
        switch ( MyPRCGetRacialType(oCreature) )
        {
            case RACIAL_TYPE_DWARF:     return 0.648;
            case RACIAL_TYPE_ELF:       return 0.883;
            case RACIAL_TYPE_GNOME:     return 0.63;
            case RACIAL_TYPE_HALFLING:  return 0.632;
            case RACIAL_TYPE_HALFORC:   return 0.997;
            // Human/half-elf will be the default value.
            case RACIAL_TYPE_HALFELF:
            case RACIAL_TYPE_HUMAN:
            default:                    return 0.988;
        }

    // Should never get here, but we need a default return value.
    return 1.0;
}


// Returns TRUE if oCreature is encumbered.
// If oCreature is not a creature, it will be considered encumbered if it has weight.
// Uses a .2da lookup. Avoid calling this in loops.
int GetIsEncumbered(object oCreature);
int GetIsEncumbered(object oCreature)
{
    int nStrength = GetAbilityScore(oCreature, ABILITY_STRENGTH);
    int nLimit = StringToInt(Get2DAString("encumbrance", "Normal", nStrength));

    return GetWeight(oCreature) > nLimit;
}


// If the caller is not encumbered, this calls JumpToObject(oTarget).
// If the caller is encumbered, sEncMessage is floated over the caller.
void JumpIfNotEncumbered(object oTarget, string sEncMessage);
void JumpIfNotEncumbered(object oTarget, string sEncMessage)
{
    if ( GetIsEncumbered(OBJECT_SELF) )
        FloatingTextStringOnCreature(sEncMessage, OBJECT_SELF, FALSE);
    else
        JumpToObject(oTarget);
}


// Converts a modifier to a string. Which is pretty much what InToString does,
// but with a plus sign for positive numbers.
string ModToString(int nMod)
{
    return ((nMod > 0) ? "+" : "") + IntToString(nMod);
}


// Transfers the local integer named sVarName from oSource to oTarget, but only
// if the integer is set on oSource. (It's a small savings, but it can prevent
// allocating memory to unneeded local variables.)
void TransferLocalInt(object oTarget, object oSource, string sVarName);
void TransferLocalInt(object oTarget, object oSource, string sVarName)
{
    int nValue = GetLocalInt(oSource, sVarName);
    if ( nValue != 0 )
        SetLocalInt(oTarget, sVarName, nValue);
}


// Transfers the local string named sVarName from oSource to oTarget, but only
// if the string is set on oSource. (It's a small savings, but it can prevent
// allocating memory to unneeded local variables.)
void TransferLocalString(object oTarget, object oSource, string sVarName);
void TransferLocalString(object oTarget, object oSource, string sVarName)
{
    string sValue = GetLocalString(oSource, sVarName);
    if ( sValue != "" )
        SetLocalString(oTarget, sVarName, sValue);
}


// -----------------------------------------------------------------------------
// Functions
// -----------------------------------------------------------------------------


// Creates a grappling rope item, in the inventory of oRecipient, from oRope and oHook.
// Returns the resulting item.
// Returns OBJECT_INVALID if the item could not be created for some reason.
//
// nValidate should be a ROPE_VALIDATE_* constant to indicate which of the hook
// and rope items should be checked that they are in fact the expected type of
// item. Ropes pass this check if their tag is "crpi_rope" or if they have a
// local string named ROPE_GRAPPLING_RESREF set. Hooks pass this check if they
// have "_graphook" in their tag.
object AttachHook(object oRope, object oHook, object oRecipient=OBJECT_SELF, int nValidate=ROPE_VALIDATE_ROPE)
{
    // Potential abort -- valid grappling hook?
    if ( nValidate & ROPE_VALIDATE_HOOK )
        if ( FindSubString(GetTag(oHook), "_graphook") < 0 )
            // Invalid hook; abort.
            return OBJECT_INVALID;

    // Get the ResRef of the item to create.
    string sNewResRef = GetLocalString(oRope, ROPE_LV_GRAP_RESREF);
    if ( sNewResRef == "" )
        // If we are not validating the rope or if the rope is valid.
        if ( !(nValidate & ROPE_VALIDATE_ROPE)  ||  GetTag(oRope) == "crpi_rope" )
            // Standard rope.
            sNewResRef = "crpi_graprope";

    // Explicit abort -- not a valid rope.
    if ( sNewResRef == "" )
        return OBJECT_INVALID;

    // Create the grappling rope.
    object oGrapRope = CreateItemOnObject(sNewResRef, oRecipient);
    if ( oGrapRope != OBJECT_INVALID )
    {
        // Allow the hook to set the name.
        string sNewName = GetLocalString(oHook, ROPE_LV_GRAP_NAME);
        if ( sNewName != "" )
        {
            SetName(oGrapRope, sNewName);
            SetLocalString(oGrapRope, ROPE_LV_GRAP_NAME, sNewName);
        }
        // Remember from what this was created.
        SetLocalString(oGrapRope, ROPE_LV_ROPE_RESREF, GetResRef(oRope));
        SetLocalString(oGrapRope, ROPE_LV_HOOK_RESREF, GetResRef(oHook));
        // Transfer local variables.
        TransferLocalInt(oGrapRope, oRope, ROPE_LV_CLIMB_MOD);
        TransferLocalInt(oGrapRope, oHook, ROPE_LV_THROW_MOD);
        // Destroy the hook and rope.
        DestroyObject(oRope);
        DestroyObject(oHook);
    }

    // Done.
    return oGrapRope;
}


// Removes the tracking of climbing, if the climbing of oRope has not progressed.
// While support is in this file, the implementation is really in crpp_rope_use.
void DeleteStage(object oClimber, int nStage, int nControlCount)
{
    // Stage deletion occurs is the status is unchanged. The status consists
    // of the control count and the stage number.
    // We support ROPE_STAGE_INVALID for the stage to mean the caller has taken
    // responsibility for checking the status.
    int bDelete = (ROPE_STAGE_INVALID == nStage);
    if ( !bDelete )
        bDelete = GetLocalInt(oClimber, ROPE_LV_CONTROL) == nControlCount  &&
                  GetLocalInt(oClimber, ROPE_LV_STAGE) == nStage;

    if ( bDelete )
    {
        // Climbing has not progressed. Clear the locals.
        DeleteLocalInt(oClimber, ROPE_LV_MODIFIER);
        DeleteLocalInt(oClimber, ROPE_LV_STAGE);
        DeleteLocalObject(oClimber, ROPE_LV_TARGET);
        // Do not clear the control counter. It must be a different number for
        // the next pass to ensure consistency.
    }
}


// Creates a grappling hook and rope items, in the inventory of oRecipient, from
// the grappling rope oGrapRop.
// Returns the resulting rope if nReturn is 1 (the default).
// Returns the resulting hook if nReturn is 2.
// Returns OBJECT_INVALID if the specified item could not be created for some reason.
object DetachHook(object oGrapRope, object oRecipient=OBJECT_SELF, int nReturn=1)
{
    // Determine the ResRef of the new rope item.
    string sNewRope = GetLocalString(oGrapRope, ROPE_LV_ROPE_RESREF);
    if ( sNewRope == "" )
        // Default rope.
        sNewRope = "crpi_rope";

    // Determine the ResRef of the hook item.
    string sHook = GetLocalString(oGrapRope, ROPE_LV_HOOK_RESREF);
    if ( sHook == "" )
        // Default hook.
        sHook = "crpi_graphook";

    // Create the new items.
    object oRope = CreateItemOnObject(sNewRope, oRecipient);
    object oHook = CreateItemOnObject(sHook, oRecipient);
    // Remember from what this was created.
    SetLocalString(oRope, ROPE_LV_GRAP_RESREF, GetResRef(oGrapRope));

    // Transfer local variables.
    TransferLocalInt(oRope, oGrapRope, ROPE_LV_CLIMB_MOD);
    TransferLocalInt(oHook, oGrapRope, ROPE_LV_THROW_MOD);
    TransferLocalString(oHook, oGrapRope, ROPE_LV_GRAP_NAME);
    // Be careful! The name of the grapping rope is only preserved if it is set
    // in the local string. (I won't assume that merely changing the name is
    // something that should be preserved across detaching/attaching.)

    // Destroy the old item if something was created.
    if ( oRope != OBJECT_INVALID  ||  oHook != OBJECT_INVALID )
        DestroyObject(oGrapRope);

    if ( nReturn == 1 )
        return oRope;
    else
        return oHook;
}


// Finishes the caller's rope-climbing animation cutscene. This is where success
// or failure is determined.
// If nDC and/or nModifier is ROPE_INT_INVALID, then the standard will be used.
// (Private, not-prototyped function.)
void DoClimbCutsceneEnding(object oRope, int nDC, int nModifier)
{
    object oClimber = OBJECT_SELF;
    int nControlCount = GetLocalInt(oClimber, ROPE_LV_CONTROL);

    // Default values.
    if ( ROPE_INT_INVALID == nDC )
        nDC = RopeClimbDC(oRope);
    if ( ROPE_INT_INVALID == nModifier )
        nModifier = RopeClimbModifier(oClimber);

    if ( FakeSkillCheck(oClimber, "Climb", nModifier, nDC) )
    {
        // Success!
        effect eHide = EffectVisualEffect(VFX_DUR_CUTSCENE_INVISIBILITY);

        // Calculate where oClimber will appear.
        float fAnimDistance = ROPE_CLIMBTOP_ANIM_DISTANCE * GetABAScaling(oClimber);
        location lRopeTop = GetLocation(GetLocalObject(oRope, ROPE_LV_LINK));
        location lTarget = GenerateFacingLocation(lRopeTop, fAnimDistance, 180.0);

        // Jump.
        ActionJumpToLocation(lTarget);
        // Cover up the awkward part of the jump.
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHide, oClimber);
        ActionDoCommand(DelayCommand(1.0, RemoveEffect(oClimber, eHide)));
        // Animate the arrival.
        ActionPlayAnimation(ANIMATION_LOOPING_CLIMBUP, 2.0, ROPE_ANIM_CLIMBUP_DURATION);

        // Cleanup.
        ActionDoCommand(DeleteStage(oClimber, ROPE_STAGE_INVALID, 0));
        ActionDoCommand(DelayCommand(1.0, SetCutsceneMode(oClimber, FALSE)));
        // Not relying on the action queue being uninterruptable for the following
        // critical cleanup (if it's skipped, no one else can use the rope until
        // the climber logs out).
        AssignCommand(GetModule(), DelayCommand(ROPE_ANIM_CLIMBUP_DURATION,
            DeleteLocalObject(oRope, ROPE_LV_CLIMBER)));
        // In case the above gets interrupted (don't know how, but let's be safe):
        DelayCommand(1.0 + ROPE_ANIM_CLIMBUP_DURATION,
            DeleteStage(oClimber, ROPE_STAGE_CLIMBING, nControlCount));
    }
    else
    {
        // Failure!
        FloatingTextStringOnCreature("Your strength fails you as you attempt the climb.", oClimber, FALSE);
        // Block any attempts to climb during the recovery period.
        SetLocalInt(oClimber, ROPE_LV_STAGE, ROPE_STAGE_RECOVER);

        // Cleanup.
        DelayCommand(ROPE_RECOVERY_TIME,
            DeleteStage(oClimber, ROPE_STAGE_RECOVER, nControlCount));
        AssignCommand(GetModule(), DelayCommand(2.0,
            DeleteLocalObject(oRope, ROPE_LV_CLIMBER)));
        DelayCommand(2.25, SetCutsceneMode(oClimber, FALSE));
    }
}


// Causes the caller to go through a cutscene depicting climbing oRope, with
// success dependent on a d20 die roll + nModifier being at least nDC.
// If the DC and/or modifier is not provided, the standard will be used.
// The bCheckEncumbered parameter should not be used outside DoClimbCutsceneWithEncumbranceCheck().
void DoClimbCutscene(object oRope, int nDC = ROPE_INT_INVALID, int nModifier = ROPE_INT_INVALID, int bCheckEncumbered = FALSE)
{
    object oClimber = OBJECT_SELF;

    // Encumbrance check?
    if ( bCheckEncumbered ) {
        if ( GetIsEncumbered(oClimber) ) {
            FloatingTextStringOnCreature("You cannot climb while encumbered.",
                                         oClimber, FALSE);
            DeleteStage(oClimber, ROPE_STAGE_CLIMBING,
                        GetLocalInt(oClimber, ROPE_LV_CONTROL));
            return;
        }
    }

    // Calculate where to stand.
    location lRope = GetLocation(oRope);
    vector vRope = GetPositionFromLocation(lRope);
    location lTarget = GenerateFacingLocation(lRope,
                        ROPE_CLIMBBOTTOM_ANIM_DISTANCE * GetABAScaling(oClimber),
                        VectorToAngle(vRope - GetPosition(oClimber)),
                        FALSE);

    // Initializations.
    SetCutsceneMode(oClimber, TRUE);
    ClearAllActions();

    // Get into position.
    ActionMoveToLocation(lTarget);
    ActionDoCommand(SetFacingPoint(vRope));
    // Can't climb with stuff in your hands.
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_LEFTHAND));
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND));

    // Prepare for the ending.
    ActionDoCommand(MoveEdgeSquatters(oRope, oClimber));
    ActionDoCommand(DelayCommand(2.75, DoClimbCutsceneEnding(oRope, nDC, nModifier)));
    // Start the animation.
    ActionPlayAnimation(ANIMATION_LOOPING_CLIMBROPE, 2.0, 3.5);
}


// Causes the caller to go through a cutscene depicting climbing oRope, with
// an encumbrance check. (This is basically a wrapper for DoClimbCutscene() that
// takes care of encumbrance.)
void DoClimbCutsceneWithEncumbranceCheck(object oRope, int nDC = ROPE_INT_INVALID, int nModifier = ROPE_INT_INVALID)
{
    // Since we're checking encumbrance, we'll need to empty the hands first
    // (in case those items modify strength).
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_LEFTHAND));
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND));
    ActionDoCommand(DoClimbCutscene(oRope, nDC, nModifier, TRUE));
}


// The caller will animate climbing down, then will jump to the other end of
// the rope whose top placeable is oRopeTop.
void EnterPit(object oRopeTop)
{
    object oRopeDrop = GetLocalObject(oRopeTop, ROPE_LV_LINK);

    // Just in case.
    ClearAllActions();

    // Need empty hands to climb.
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND));
    ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_LEFTHAND));

    // The climbing.
    ActionPlayAnimation(ANIMATION_LOOPING_CLIMBDOWN, 0.5, 2.0);
    ActionDoCommand(JumpIfNotEncumbered(oRopeDrop, "You cannot climb while encumbered."));
}


// Converts the rope placeable oRopeTop (and its linked placeable) into a
// rope item in oRecipient's inventory.
// Wrapper for GetRope() that is suitable for, e.g., ActionDoCommand().
void GatherRope(object oRopeTop, object oRecipient=OBJECT_SELF)
{
    GetRope(oRopeTop, oRecipient);
}


// Converts the rope placeable oRopeTop (and its linked placeable) into a
// rope item in oRecipient's inventory.
// Returns the resulting item.
// Returns OBJECT_INVALID if the item could not be created for some reason.
object GetRope(object oRopeTop, object oRecipient=OBJECT_SELF)
{
    object oRopeDrop = GetLocalObject(oRopeTop, ROPE_LV_LINK);

    // Determine the ResRef of the item to create.
    string sRopeResRef = GetLocalString(oRopeTop, ROPE_LV_ITEM_RESREF);
    if ( sRopeResRef == "" )
        // Use the default rope ResRef.
        sRopeResRef = "crpi_rope";

    // Recreate the rope item.
    object oRopeItem = CreateItemOnObject(sRopeResRef, oRecipient);

    // Make sure the item was created.
    if ( oRopeItem != OBJECT_INVALID )
    {
        // Transfer local variables.
        TransferLocalString(oRopeItem, oRopeTop, ROPE_LV_GRAP_NAME);
        TransferLocalString(oRopeItem, oRopeTop, ROPE_LV_GRAP_RESREF);
        TransferLocalString(oRopeItem, oRopeTop, ROPE_LV_HOOK_RESREF);
        TransferLocalString(oRopeItem, oRopeTop, ROPE_LV_ROPE_RESREF);
        TransferLocalInt(oRopeItem, oRopeTop, ROPE_LV_THROW_MOD);
        // The climb modifiers should be the same on oRopeTop and oRopeDrop,
        // but in case they are not, give priority to whichever is set, and
        // if both are set, let oRopeDrop overwrite oRopeTop.
        TransferLocalInt(oRopeItem, oRopeTop,  ROPE_LV_CLIMB_MOD);
        TransferLocalInt(oRopeItem, oRopeDrop, ROPE_LV_CLIMB_MOD);

        // Destroy the rope placeables.
        DestroyObject(oRopeTop);
        DestroyObject(oRopeDrop);
    }

    // Done.
    return oRopeItem;
}


// Looks for (and returns) the closest object to lTarget, in sight of oSource,
// with a tag of either "PIT" or "PIT_EDGE".
object GetNearestGrapplingTarget(location lTarget, object oSource)
{
    object oRealTarget = OBJECT_INVALID;
    string sTag = "";
    float fSourceZ = GetPosition(oSource).z;
    vector vTarget = GetPositionFromLocation(lTarget);
    vector vIterator;

    // Loop through the nearby objects.
    int nCount = 1;
    object oIterator = GetNearestObjectToLocation(OBJECT_TYPE_ALL, lTarget, 1);
    while ( oIterator != OBJECT_INVALID  &&  oRealTarget == OBJECT_INVALID )
    {
        vIterator = GetPosition(oIterator);

        // Check for exceeding the max search range.
        if ( ROPE_MAX_RANGE < VectorMagnitude(vTarget - vIterator) )
            // Abort the loop.
            oIterator = OBJECT_INVALID;
        else
        {
            // Check for a tag match.
            sTag = GetTag(oIterator);
            if ( sTag == "PIT"  ||  sTag == "PIT_EDGE" )
                // Check for being close enough vertically.
                if ( ROPE_MAX_Z_DIFF > fabs(fSourceZ - vIterator.z) )
                    // Only count the match if oSource has line-of-sight.
                    if ( LineOfSightObject(oSource, oIterator) )
                        // Found the real target.
                        oRealTarget = oIterator;

            // Update the loop.
            oIterator = GetNearestObjectToLocation(OBJECT_TYPE_ALL, lTarget, ++nCount);
        }
    }//while

    // Done.
    return oRealTarget;
}


// Looks for (and returns) the closest object to lTarget, in sight of oSource,
// with a tag of "PIT".
object GetNearestPitTarget(location lTarget, object oSource)
{
    object oRealTarget = OBJECT_INVALID;
    float fSourceZ = GetPosition(oSource).z;
    vector vTarget = GetPositionFromLocation(lTarget);
    vector vIterator;

    // Loop through the nearby objects.
    int nCount = 1;
    object oIterator = GetNearestObjectToLocation(OBJECT_TYPE_ALL, lTarget, 1);
    while ( oIterator != OBJECT_INVALID  &&  oRealTarget == OBJECT_INVALID )
    {
        vIterator = GetPosition(oIterator);

        // Check for exceeding the max search range.
        if ( ROPE_MAX_RANGE < VectorMagnitude(vTarget - vIterator) )
            // Abort the loop.
            oIterator = OBJECT_INVALID;
        else
        {
            // Check for a tag match.
            if ( GetTag(oIterator) == "PIT" )
                // Check for being close enough vertically.
                if ( ROPE_MAX_Z_DIFF > fabs(fSourceZ - vIterator.z) )
                    // Only count the match if oSource has line-of-sight.
                    if ( LineOfSightObject(oSource, oIterator) )
                        // Found the real target.
                        oRealTarget = oIterator;

            // Update the loop.
            oIterator = GetNearestObjectToLocation(OBJECT_TYPE_ALL, lTarget, ++nCount);
        }
    }//while

    // Done.
    return oRealTarget;
}


// Sets the necessary local variables on the two rope placeables that represent
// a rope transition.
// oTop and oDrop are the two placeables.
// oRope is the rope item being used to create this transition.
void InitRopeTransition(object oTop, object oDrop, object oRope)
{
    // Link the rope placeables.
    SetLocalObject(oTop, ROPE_LV_LINK, oDrop);
    SetLocalObject(oDrop, ROPE_LV_LINK, oTop);

    // Bookkeeping.
    SetLocalString(oTop, ROPE_LV_ITEM_RESREF, GetResRef(oRope));
    TransferLocalString(oTop, oRope, ROPE_LV_GRAP_NAME);
    TransferLocalString(oTop, oRope, ROPE_LV_GRAP_RESREF);
    TransferLocalString(oTop, oRope, ROPE_LV_HOOK_RESREF);
    TransferLocalString(oTop, oRope, ROPE_LV_ROPE_RESREF);
    TransferLocalInt(oTop,  oRope, ROPE_LV_THROW_MOD);
    TransferLocalInt(oTop,  oRope, ROPE_LV_CLIMB_MOD); // In case oDrop does not exist.
    TransferLocalInt(oDrop, oRope, ROPE_LV_CLIMB_MOD);
}


// Creates the rope transition defined by oTarget, using the item oRope.
// sTopResRef specifies (as a ResRef) which of the top placeables gets used.
// oLowerer is assumed to be in position (near the top of the transition).
// sDropResRef specifies (as a ResRef) the bottom (drop) placeable to use.
void LowerRope(object oRope, object oTarget, string sTopResRef="crpp_ropebundle", object oLowerer=OBJECT_SELF, string sDropResRef="crpp_ropedrop")
{
    // The top rope placeable goes right in front of oLowerer.
    location lTop = GenerateAwayLocation(GetLocation(oLowerer), 1.0);
    // The location of the bottom rope placeable is referenced via oTarget.
    string sDestination = GetLocalString(oTarget, "DESTINATION");
    location lDrop = GetLocation(GetObjectByTag(sDestination));

    // Create and link the rope placeables.
    object oRopeTop = CreateObject(OBJECT_TYPE_PLACEABLE, sTopResRef, lTop);
    object oRopeDrop = CreateObject(OBJECT_TYPE_PLACEABLE, sDropResRef, lDrop);
    InitRopeTransition(oRopeTop, oRopeDrop, oRope);

    //Destroy the rope item.
    DestroyObject(oRope);
}


// Moves all too-close creatures (the "edge squatters") away from where oClimber
// will appear after climbing oRope.
void MoveEdgeSquatters(object oRope, object oClimber)
{
    // Calculate where oClimber will appear.
    float fDistance = ROPE_CLIMBTOP_ANIM_DISTANCE * GetABAScaling(oClimber);
    location lRopeTop = GetLocation(GetLocalObject(oRope, ROPE_LV_LINK));
    location lTarget = GenerateFacingLocation(lRopeTop, fDistance, 180.0);
    // Calculate where to send the edge squatters.
    location lGetBack = GenerateFacingLocation(lTarget, ROPE_EDGESQUATTER_DISTANCE, 180.0);

    // Loop through all nearby creatures.
    object oSquatter = GetFirstObjectInShape(SHAPE_SPHERE, ROPE_EDGESQUATTER_DISTANCE, lTarget);
    while ( oSquatter != OBJECT_INVALID )
    {
        // Move the squatter out of the way.
        AssignCommand(oSquatter, ClearAllActions());
        AssignCommand(oSquatter, JumpToLocation(lGetBack));
        FloatingTextStringOnCreature("Someone is climbing up the rope.", oSquatter, FALSE);
        // Update the loop.
        oSquatter = GetNextObjectInShape(SHAPE_SPHERE, ROPE_EDGESQUATTER_DISTANCE, lTarget);
    }
}


// Creates the rope transition defined by oTarget, using the item oRope.
// sTopResRef specifies (as a ResRef) which of the top placeables gets used.
// sDropResRef specifies (as a ResRef) the bottom (drop) placeable to use.
// This version is for a rope going up from oTarget.
void RaiseRope(object oRope, object oTarget, string sTopResRef="crpp_graphook", string sDropResRef="crpp_ropedrop")
{
    // The bottom rope placeable goes where the target is.
    location lDrop = GetLocation(oTarget);
    // The location of the top rope placeable is referenced via oTarget.
    string sDestination = GetLocalString(oTarget, "DESTINATION");
    location lTop = GetLocation(GetObjectByTag(sDestination));

    // Create and link the rope placeables.
    object oRopeTop = CreateObject(OBJECT_TYPE_PLACEABLE, sTopResRef, lTop);
    object oRopeDrop = CreateObject(OBJECT_TYPE_PLACEABLE, sDropResRef, lDrop);
    InitRopeTransition(oRopeTop, oRopeDrop, oRope);

    //Destroy the rope item.
    DestroyObject(oRope);
}


// Calculates the DC for climbing oRope.
// The rope can modify the standard DC (10) by means of a local integer named
// ROPE_CLIMB_MODIFIER (which is the value of the symbolic constant
// ROPE_LV_CLIMB_MOD). This custom modifier is added to the DC.
int RopeClimbDC(object oRope)
{
    return  10 + GetLocalInt(oRope, ROPE_LV_CLIMB_MOD);
}


// Calculates oClimber's modifier to the die roll when climbing a rope.
// The climber can have a custom modifier by means of a local integer named
// ROPE_CLIMB_MODIFIER (which is the value of the symbolic constant
// ROPE_LV_CLIMB_MOD). This custom modifier is added to the other modifiers.
int RopeClimbModifier(object oClimber)
{
    return  GetAbilityModifier(ABILITY_STRENGTH, oClimber) + // strength-based skill
            GetLevelByClass(CLASS_TYPE_ROGUE, oClimber) +    // class benefit
            GetLevelByClass(CLASS_TYPE_ASSASSIN, oClimber) + // class benefit
            -GetWeight(oClimber)/400 +                       // harder when hauling stuff
            -GetWeight(GetItemInSlot(INVENTORY_SLOT_CHEST, oClimber))/50 + // harder in heavier armor
            GetLocalInt(oClimber, ROPE_LV_CLIMB_MOD);        // custom modifier
}


// Performs a check to see if a thrown rope (oRope) hits its target (oTarget).
// The rope can modify the roll, and the target can modify the DC, through
// local variables on them. The thrower can also receive a modifier through
// a local variable. (Gloves of throwing?) All of these local variables are
// integers named ROPE_THROW_MODIFIER (which is the value of the symbolic
// constant ROPE_LV_THROW_MOD).
int RopeThrowCheck(object oRope, object oTarget, object oThrower=OBJECT_SELF)
{
    // Get the modifiers to the die roll.
    int nThrowerMod = GetAbilityModifier(ABILITY_DEXTERITY, oThrower) +
                      GetAbilityModifier(ABILITY_STRENGTH, oThrower) / 2 +
                      GetLocalInt(oThrower, ROPE_LV_THROW_MOD);
    int nRopeMod = GetLocalInt(oRope, ROPE_LV_THROW_MOD);

    // Calculate the DC. Base DC is 13.
    int nDC = 13 + GetLocalInt(oTarget, ROPE_LV_THROW_MOD);

    // Roll it and return.
    return FakeSkillCheck(oThrower, "Throw", nThrowerMod + nRopeMod, nDC);
}

