//::///////////////////////////////////////////////
//:: ee_earth_inc
//:://////////////////////////////////////////////
/*
    Include script for scripts handling the earth
    elementals of the Temple of Elemental Evil.

    (This is primarily needed because the combat
    AI and user-defined event handler both need
    access to parts of this.)
*/
//:://////////////////////////////////////////////


#include "x0_i0_walkway"


// -----------------------------------------------------------------------------
// Settings that affect behavior (might be changed at some point).


// Tag to identify these elementals. A number gets appended to this.
// (Does not need to match any blueprint.)
// It is assumed at various places that this is 8 characters long.
const string EARTH_TAG_BASE = "EE_Earth";

// Tag of the area where all this is supposed to take place.
const string EARTH_AREA_TAG = "EE_Earth";

// The number of seconds an elemental will stand frozen at its post (spot "IV").
const float EARTH_POST_TIME = 90.0;

// The amount of XP given out for dousing an elemental with blood.
const int EARTH_EWER_XP = 200;

// The number of minutes in the respawn timer.
// This is slightly odd in that the timer starts when the earthies are spawned,
// but only has an effect if they are killed. (If they are despawned, then they
// can respawn right away.)
const int EARTH_RESPAWN_TIME = 256;

// Enemies must be within this distance for us to react to them.
// Ideally, this should be a distance supported by TK_CreateDetectorOnObject() in tk_detector_inc.
const float MAX_RANGE = 5.0;


// Probably will never be changed, but this is referenced in several places:
// The number of earth elementals to handle.
const int NUM_SENTRIES = 4;


// -----------------------------------------------------------------------------
// Settings that would only need to be changed to resolve a conflict.
// (Mostly defined because they are used in multiple places and need to be consistent.)


// Custom event numbers.
const int EVENT_USER_DEFINED_PRESPAWN  = 1510; // BioWare-defined.
const int EVENT_USER_DEFINED_POSTSPAWN = 1511; // BioWare-defined.
const int EVENT_INTRUDER = 2001;
const int EVENT_PATROL   = 2010;
const int EVENT_TO_POST  = 2061;

// State tracking.
const string LV_STATE = "MyState";
const int STATE_INITIAL  = 0; // Not really used, but the zero state should be accounted for.
const int STATE_FROZEN   = 1;
const int STATE_SENTRY   = 2;
const int STATE_POST     = 3;
const int STATE_FRENZY   = 4;
const int STATE_APPEASED = 5;

// Rogue Romaj tracking.
const string LV_ROMAJ_EXIT = "EE_ROMAJ_Exited_Earth_Path";

// Linking elementals and spawn points.
const string LV_ELEMENTAL = "MyElemental";
const string LV_ORIGIN    = "MySpawnMarker";
const string LV_AREA      = "MyHomeArea";


// -----------------------------------------------------------------------------


// Causes the caller to attack the nearest seen/perceived enemy, if that creature
// is within fRange meters.
// (If fRange is negative, then the range will not matter.)
// Simplified tactics for the earth elemental sentries are used.
void AttackNearestInRange(float fRange=-1.0);

// Freezes oSelf until further notice.
void Freeze(object oSelf=OBJECT_SELF);
// Freezes oSelf for a few turns.
void FreezePost(object oSelf=OBJECT_SELF);
// Removes the "freeze" effects applied by Freeze() or FreezePost().
void Thaw(object oSelf=OBJECT_SELF);
// Moves the caller to its fourth waypoint and freezes for a while.
void GoToPost(object oSelf=OBJECT_SELF);

// Returns TRUE if oPC is wearing the special robe that makes earthies friendly.
int GetIsEarthFriend(object oPC);
// Returns TRUE if there is still an unappeased earth elemental in the area
// in which oWho currently is. (oWho cannot be the area.)
int GetEarthSentriesWary(object oWho);

// Make the caller walk through their waypoints in a cyclic fashion, ignoring
// the presence of enemies.
void WalkCyclicWaypoints();


// -----------------------------------------------------------------------------


// Causes the caller to attack the nearest seen/perceived enemy, if that creature
// is within fRange meters.
// (If fRange is negative, then the range will not matter.)
// Simplified tactics for the earth elemental sentries are used.
void AttackNearestInRange(float fRange=-1.0)
{
    object oSelf = OBJECT_SELF;

    // If we have either power attack mode, use it.
    SetActionMode(oSelf, ACTION_MODE_POWER_ATTACK, TRUE);
    SetActionMode(oSelf, ACTION_MODE_IMPROVED_POWER_ATTACK, TRUE);

    // Give priority to seen targets.
    object oTarget = GetNearestCreature(CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN, oSelf, 1,
                                        CREATURE_TYPE_IS_ALIVE, TRUE,
                                        CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY);
    if ( oTarget != OBJECT_INVALID  &&  ( fRange < 0.0  ||  fRange >= GetDistanceToObject(oTarget) ) )
    {
        // Attack!
        ClearAllActions();
        ActionAttack(oTarget);  // Intentionally not DetermineCombatRound().
    }
    else
    {
        // Nothing seen; try heard.
        oTarget = GetNearestCreature(CREATURE_TYPE_PERCEPTION, PERCEPTION_HEARD, oSelf, 1,
                                     CREATURE_TYPE_IS_ALIVE, TRUE,
                                     CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY);
        if ( oTarget != OBJECT_INVALID  &&  ( fRange < 0.0  ||  fRange >= GetDistanceToObject(oTarget) ) )
        {
            // We'll want to interrupt whatever we are doing so we can find this creature.
            ClearAllActions();

            // This is for ambience and potential debugging -- the battle cry
            // probably indicates that the earthy is going after a non-seen target.
            // (It would be VOICE_CHAT_ENEMIES, but few creatures have that.)
            PlayVoiceChat(VOICE_CHAT_BATTLECRY2, oSelf);

            // To define "near", I checked the distance an elemental will be at
            // if the elemental is attacking a non-retaliating player character.
            int bNear = GetDistanceToObject(oTarget) <= 3.0;

            // Hiders who cannot move silently will only get so far here.
            // Watch out invisible ones! :evil:
            if ( bNear  &&  LineOfSightObject(oSelf, oTarget) )
                ActionAttack(oTarget);    // Intentionally not DetermineCombatRound().
            else
            {
                // Try to spot this sneaky one.
                SetActionMode(oSelf, ACTION_MODE_DETECT, TRUE);
                // Prevent overstacking of actions if we are already pretty close.
                if ( !bNear )
                {
                    ActionMoveToLocation(GetLocation(oTarget), TRUE);
                    // Give it another go.
                    ActionDoCommand(AttackNearestInRange(fRange));
                }
            }
        }
        else
        {
            // No one around? Patrol, I guess.
            WalkCyclicWaypoints();
            // This might make the AI behave nicer.
            DeleteLocalInt(oSelf, "AIIntruder");
        }
    }
}


// Helper function so that the freeze animation effect is not applied if oTarget
// is released from its cutscene paralysis before this is called.
void FreezeAnimationIfCSParalyzed(object oTarget)
{
    // Iterate through all effects on oTarget.
    effect eFind = GetFirstEffect(oTarget);
    while ( GetIsEffectValid(eFind) )
    {
        // Look for our cutscene paralysis.
        if ( GetEffectCreator(eFind) == OBJECT_SELF  &&                 // NOTE: Normally the paralysis should be the only effect,
             GetEffectType(eFind) == EFFECT_TYPE_CUTSCENE_PARALYZE )    //       So we will not assign OBJECT_SELF to a variable.
        {
            // OK, still paralyzed
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                                EffectVisualEffect(VFX_DUR_FREEZE_ANIMATION), oTarget);
            return;
        }
        // Update the loop.
        eFind = GetNextEffect(oTarget);
    }
}
// Freezes oSelf until further notice.
void Freeze(object oSelf=OBJECT_SELF)
{
    // Do not move!
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectCutsceneParalyze()), oSelf);
    // Do not even flinch! (Delayed to allow the appear animation to finish.)
    DelayCommand(4.0, FreezeAnimationIfCSParalyzed(oSelf));
    SetLocalInt(oSelf, LV_STATE, STATE_FROZEN);
}


// Freezes oSelf for a few turns.
void FreezePost(object oSelf=OBJECT_SELF)
{
    // Do not move!
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, // Temporary as a back-up measure to Thaw().
                        SupernaturalEffect(EffectCutsceneParalyze()), oSelf, 1.0 + EARTH_POST_TIME);
    SetLocalInt(oSelf, LV_STATE, STATE_POST);
    // After a turn we can move again.
    // (This does more than just remove the paralysis, so is not redundant.)
    DelayCommand(EARTH_POST_TIME, Thaw(oSelf));
}


// Removes the "freeze" effects applied by Freeze() or FreezePost().
void Thaw(object oSelf=OBJECT_SELF)
{
    // Quick abort since this may be called multiple times.
    int nState = GetLocalInt(oSelf, LV_STATE);
    if ( nState != STATE_FROZEN  &&  nState != STATE_POST )
        return;

    // Disrupt any actions that might have been assigned while frozen.
    ClearAllActions();

    // Iterate through all effects on us.
    effect eFind = GetFirstEffect(oSelf);
    while ( GetIsEffectValid(eFind) )
    {
        // Look for the effects used to make us freeze earlier.
        if ( GetEffectCreator(eFind) == oSelf )
        {
            int nType = GetEffectType(eFind);
            if ( nType == EFFECT_TYPE_CUTSCENE_PARALYZE   ||
                 nType == EFFECT_TYPE_VISUALEFFECT )
                // Found one. Remove it.
                RemoveEffect(oSelf, eFind);
        }

        // Update the loop.
        eFind = GetNextEffect(oSelf);
    }

    // Update our state.
    SetLocalInt(oSelf, LV_STATE, nState == STATE_FROZEN ? STATE_SENTRY : STATE_FRENZY);

    // If done with our post, we should attack.
    // (Assigned so that the paralysis is removed first.)
    if ( nState == STATE_POST )
        AssignCommand(oSelf, AttackNearestInRange());
}


// Moves the caller to its fourth waypoint and freezes for a while.
void GoToPost(object oSelf=OBJECT_SELF)
{
    ClearAllActions();

    object oPost = GetNearestObjectByTag("WP_" + GetTag(oSelf) + "_04", oSelf);
    // Move into position.
    ActionMoveToObject(oPost, FALSE, 0.0);
    ActionDoCommand(SetFacing(GetFacing(oPost)));
    // Freeze.
    ActionDoCommand(FreezePost(oSelf));
    // Do not allow interruptions.
    ActionDoCommand(SetCommandable(TRUE, oSelf));
    SetCommandable(FALSE, oSelf);
}


// Returns TRUE if oPC is wearing the special robe that makes earthies friendly.
int GetIsEarthFriend(object oPC)
{
    return "EE_ROBE_ROMAJ" == GetTag(GetItemInSlot(INVENTORY_SLOT_CHEST, oPC));
}


// Returns TRUE if there is still an unappeased earth elemental in the area
// in which oWho currently is. (oWho cannot be the area.)
int GetEarthSentriesWary(object oWho)
{
    object oSentry = OBJECT_INVALID;

    // Loop through possible sentries.
    int nCount = 0;
    while ( nCount++ < NUM_SENTRIES )
    {
        oSentry = GetNearestObjectByTag(EARTH_TAG_BASE + IntToString(nCount), oWho);
        if ( oSentry != OBJECT_INVALID  &&  STATE_APPEASED != GetLocalInt(oSentry, LV_STATE) )
            // Found an active sentry.
            return TRUE;
    }

    // No active sentries found.
    return FALSE;
}


// -----------------------------------------------------------------------------
// WalkWaypoints replacements.
// These allow cyclical patrols (instead of back-and-forth), but lack support
// for night patrols (because these earth elementals do not need that).
// In addition, we never run, and there is an extra delay when facing in the
// direction of a waypoint.
// -----------------------------------------------------------------------------


// Get the creature's next waypoint, using a cycle rather than back-and-forth.
object GetNextCyclicWalkWayPoint(object oCreature=OBJECT_SELF);
object GetNextCyclicWalkWayPoint(object oCreature=OBJECT_SELF)
{
    int nNumPoints = GetLocalInt(oCreature, "WP_NUM");
    int nNextPoint = GetLocalInt(oCreature, "WP_CUR") + 1;

    // Check for needing to go back to the beginning.
    if ( nNextPoint > nNumPoints )
        nNextPoint = 1;

    // Remember where we are and return.
    SetLocalInt(oCreature, "WP_CUR", nNextPoint);
    SetLocalInt(oCreature, "WPC_CUR", nNextPoint);
    return GetLocalObject(oCreature, "WP_" + IntToString(nNextPoint));
}


// Make the caller walk through their waypoints in a cyclic fashion, ignoring
// the presence of enemies.
// Trimmed down to just what is needed in the recursion.
void WalkCyclicWaypointsInternal()
{
    // Get the next destination.
    object oWay = GetNextCyclicWalkWayPoint(OBJECT_SELF);
    if ( GetIsObjectValid(oWay) )
    {
        // Move to the next waypoint.
        ClearAllActions();
        ActionMoveToObject(oWay, FALSE, 0.0);
        ActionWait(1.0);

        // Set facing if desired.
        if ( GetLocalInt(oWay, "X2_L_WAYPOINT_SETFACING") )
        {
            ActionDoCommand(SetFacing(GetFacing(oWay)));
            ActionWait(1.5);
        }

        // Recurse.
        ActionDoCommand(WalkCyclicWaypointsInternal());
     }
}


// Make the caller walk through their waypoints in a cyclic fashion, ignoring
// the presence of enemies.
void WalkCyclicWaypoints()
{
    object oSelf = OBJECT_SELF;

    // Do not interrupt combat.
    if ( GetIsFighting(oSelf) )
        return;
    // Do not interrupt the current circuit.
    int nAction = GetCurrentAction(oSelf);
    if ( nAction == ACTION_MOVETOPOINT  ||  nAction == ACTION_WAIT )
        // Special check to make sure the standard WalkWaypoints() has not taken
        // over. (Not perfect, but should be good enough.)
        if ( GetLocalInt(oSelf, "WP_CUR") == GetLocalInt(oSelf, "WPC_CUR") )
            return;

    // Verify that we are supposed to walk at this point.
    switch ( GetLocalInt(oSelf, LV_STATE) )
    {
        case STATE_INITIAL: // This includes creatures that have no state for whatever reason.
        case STATE_SENTRY:
                // Support search mode.
                if ( GetSpawnInCondition(NW_FLAG_SEARCH) )
                        SetActionMode(oSelf, ACTION_MODE_DETECT, TRUE);
                // Make the current waypoint the next one, so we don't skip
                // ahead if this is interrupted.
                SetLocalInt(oSelf, "WP_CUR", GetLocalInt(oSelf, "WP_CUR")-1);
                WalkCyclicWaypointsInternal();
                break;

        case STATE_FROZEN:
        case STATE_POST:
        case STATE_APPEASED:
                // Do nothing.
                break;

        case STATE_FRENZY:
        default:
                // Patrols are no longer adequate. More aggressive hunt for intruders.
                if ( nAction != ACTION_RANDOMWALK )
                {
                    ClearAllActions();
                    ActionRandomWalk();
                }
    }
}

