//::///////////////////////////////////////////////
//:: Name wog_def_spawn
//:://////////////////////////////////////////////
/*
    Default OnSpawn script, with lots of options
    configurable with local variables on the
    creature.


    Local variable flags (integers that if non-zero turn on something):

    X2_USERDEFINED_ATTACKED
        Causes the OnPhysicalAttacked event to also fire the user-defined version.
    X2_USERDEFINED_COMBATROUND
        Causes the OnEndCombatRoundEnd event to also fire the user-defined version.
    X2_USERDEFINED_CONVERSATION
        Causes the OnConversation event to also fire the user-defined version.
    X2_USERDEFINED_DAMAGED
        Causes the OnDamaged event to also fire the user-defined version.
    X2_USERDEFINED_DISTURBED
        Causes the OnDisturbed event to also fire the user-defined version.
    X2_USERDEFINED_HEARTBEAT
        Causes the OnHeartbeat event to also fire the user-defined version.
    X2_USERDEFINED_PERCEPTION
        Causes the OnPerception event to also fire the user-defined version.
    X2_USERDEFINED_SPELLCASTAT
        Causes the OnSpellCastAt event to also fire the user-defined version.

    X2_L_SPAWN_ANIMATED
        Appear using the "EffectAppear" animation instead of fading in.

    X2_L_SPAWN_COMBAT_CONVO
        Say a one-line greeting (in their conversation file) before attacking.
        (Put [NW_D2_GenCheck] in the "Text Appears When" field of the "greeting"
        in the conversation file, and don't attach any player responses.

    X2_L_SPAWN_FAST_BUFF
        Insta-buff upon encountering an enemy.

    X2_L_SPAWN_PERCEIVE_CONVO
        Say a one-line greeting (in their conversation file) upon perceiving the
        player. (Put [NW_D2_GenCheck] in the "Text Appears When" field of the
        greeting in the conversation file, and don't attach any player responses.

    X2_L_SPAWN_STATUE
        Causes the creature to be petrified upon spawning.

    X2_L_SPAWN_USE_AMBIENT *
        Use common animations it possesses, use social ones to any other
        nearby friendly NPCs, and wander randomly.

    X2_L_SPAWN_USE_AMBIENT_IMMOBILE *
        Use common animations it possesses, and use social ones to any other
        nearby friendly NPCs.

    X2_L_SPAWN_USE_DAY_NIGHT
        Use different waypoints while doing WalkWayPoints() at night.

    X2_L_SPAWN_USE_SEARCH *
        Go into search mode while doing WalkWayPoints().

    X2_L_SPAWN_USE_STEALTH *
        Go into stealth mode while doing WalkWayPoints().

    X2_L_SPAWN_SEE_INVISIBLE
        Gets permanent see invisibility.


    Other local variables of note:

    X2_L_SPAWN_COMBAT_TACTICS (string)
        ranged - Will attempt to stay at ranged attack distance from their target.
        defend - Will use defensive combat feats and parry.
        ambush - Will go stealthy/invisible and attack, then run away and try repeat.
        coward - Will attempt to flee attackers.

    X2_L_SPAWN_COMBAT_ESCAPE (string)
        leave           - Flee to a waypoint and do not return.
        return          - Flee to a waypoint and return a short time later.
        teleport        - Teleport to safety and do not return.
        teleport-return - Teleport to safety and return a short time later.
    The two "return" options probably do not work, and the others might
    not work (according to various comments; did not check where they are used).

    X2_L_NUMBER_OF_ATTACKS (integer) *
        Sets the number of attacks per round. Can be 1 through 6.

    X2_USERDEFINED_ONSPAWN_EVENTS (integer) *
        1 - Fire user-defined event 1510 (pre-spawn)
        2 - Fire user-defined event 1511 (post-spawn)
        3 - Fire both events
    There really is no difference between the pre- and post- events, but both
    need to be supported for backwards compatibility.

    X3_HORSE_OWNER_TAG (string) *
        The value is the tag of a different creature. If this
        other creature is found, the spawning creature will
        become a henchman of that other creature.


    * Locals marked with an asterisk are standard, meaning they also work if
      x2_def_spawn (or possibly nw_c2_default9) is used instead of this script.
*/
//:://////////////////////////////////////////////
//:: Created By: Keith Warner, Georg Zoeller
//:: Created On: June 11/03
//:://////////////////////////////////////////////


#include "x2_inc_switches"
#include "x0_i0_spawncond"


const int EVENT_USER_DEFINED_PRESPAWN = 1510;
const int EVENT_USER_DEFINED_POSTSPAWN = 1511;


// Handles transformation of oStatue into a statue.
// Intended to be called on a delay in case the petrification would interfere
// with other spawning stuff.
void MakeStatue(object oStatue);
// Get oObject's local integer variable sVarName, then deletes that local integer.
int GetSingleUseLocalInt(object oObject, string sVarName);
// Get oObject's local string variable sVarName, then deletes that local string.
string GetSingleUseLocalString(object oObject, string sVarName);


void main()
{
    // For efficiency, cache some values in variables.
    object oSelf = OBJECT_SELF;
    int    nSpecEvent = GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_ONSPAWN_EVENTS");
    int    nAttacks   = GetSingleUseLocalInt(oSelf, CREATURE_VAR_NUMBER_OF_ATTACKS);
    string sMasterTag = GetSingleUseLocalString(oSelf, "X3_HORSE_OWNER_TAG");
    string sTactics   = GetStringLowerCase(GetSingleUseLocalString(oSelf, "X2_L_SPAWN_COMBAT_TACTICS"));
    string sEscape    = GetStringLowerCase(GetSingleUseLocalString(oSelf, "X2_L_SPAWN_COMBAT_ESCAPE"));

    // Pre-spawn event
    if ( nSpecEvent & 0x01 ) // Accepts any odd number, in particular 1 and 3.
        SignalEvent(oSelf, EventUserDefined(EVENT_USER_DEFINED_PRESPAWN));

    // Spawn as a henchman.
    if ( sMasterTag != "" )
    {
        // Look for the specified master.
        object oMaster = GetNearestObjectByTag(sMasterTag, oSelf);
        if ( GetObjectType(oMaster) != OBJECT_TYPE_CREATURE )
            // No nearby creature, so check the full module.
            oMaster = GetObjectByTag(sMasterTag);

        // Verify master exists.
        if ( GetObjectType(oMaster) == OBJECT_TYPE_CREATURE )
            AddHenchman(oMaster, oSelf);
    }

    // Fix for the new golems to reduce their number of attacks.
    if ( nAttacks > 0 )
        SetBaseAttackBonus(nAttacks, oSelf);


    // **** Spawn-in conditions set by local variables. ****

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_STATUE") )
        // Delayed in case this might interfere with other spawning stuff.
        DelayCommand(0.8, MakeStatue(oSelf));

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_SEE_INVISIBLE") )
        ApplyEffectToObject(DURATION_TYPE_PERMANENT,
            SupernaturalEffect(EffectSeeInvisible()), oSelf);

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_FAST_BUFF") )
        SetSpawnInCondition(NW_FLAG_FAST_BUFF_ENEMY);

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_PERCEIVE_CONVO") )
        SetSpawnInCondition(NW_FLAG_SPECIAL_CONVERSATION);

    // The SHOUT_ATTACK_MY_TARGET flag appears to do nothing. Skipping.

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_COMBAT_CONVO") )
        SetSpawnInCondition(NW_FLAG_SPECIAL_COMBAT_CONVERSATION);

    // "X2_L_SPAWN_USE_STEALTH" is handled by nw_c2_default9.

    // "X2_L_SPAWN_USE_SEARCH" is handled by nw_c2_default9.

    // The SET_WARNINGS flag is incomplete. Skipping.

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_USE_DAY_NIGHT") )
        SetSpawnInCondition(NW_FLAG_DAY_NIGHT_POSTING);

    if ( GetSingleUseLocalInt(oSelf, "X2_L_SPAWN_ANIMATED") )
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectAppear(), oSelf);

    // "X2_L_SPAWN_USE_AMBIENT_IMMOBILE" is handled by nw_c2_default9.

    // "X2_L_SPAWN_USE_AMBIENT" is handled by nw_c2_default9.

    // Animation conditions are after still commented out, so moved to after
    // the other conditions.

    // Special combat tactics
    if ( sTactics == "" )
        { } // Do nothing. Checked first for efficiency.
    else if ( sTactics == "ranged" )
        SetCombatCondition(X0_COMBAT_FLAG_RANGED);
    else if ( sTactics == "defend" )
        SetCombatCondition(X0_COMBAT_FLAG_DEFENSIVE);
    else if ( sTactics == "ambush" )
        SetCombatCondition(X0_COMBAT_FLAG_AMBUSHER);
    else if ( sTactics == "coward" )
        SetCombatCondition(X0_COMBAT_FLAG_COWARDLY);

    // Escape commands
    if ( sEscape == "" )
        { } // Do nothing. Checked first for efficiency.
    else if ( sEscape == "return" )
        SetCombatCondition(NW_FLAG_ESCAPE_RETURN);
    else if ( sEscape == "leave" )
        SetCombatCondition(NW_FLAG_ESCAPE_LEAVE);
    else if ( sEscape == "teleport" )
        SetCombatCondition(NW_FLAG_TELEPORT_LEAVE);
    else if ( sEscape == "teleportreturn"  ||  sEscape == "teleport-return" )
        SetCombatCondition(NW_FLAG_TELEPORT_RETURN);

    // User-defined event hooks
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_HEARTBEAT") )
        SetSpawnInCondition(NW_FLAG_HEARTBEAT_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_PERCEPTION") )
        SetSpawnInCondition(NW_FLAG_PERCIEVE_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_ATTACKED") )
        SetSpawnInCondition(NW_FLAG_ATTACK_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_DAMAGED") )
        SetSpawnInCondition(NW_FLAG_DAMAGED_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_DISTURBED") )
        SetSpawnInCondition(NW_FLAG_DISTURBED_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_COMBATROUND") )
        SetSpawnInCondition(NW_FLAG_END_COMBAT_ROUND_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_CONVERSATION") )
        SetSpawnInCondition(NW_FLAG_ON_DIALOGUE_EVENT);
    if ( GetSingleUseLocalInt(oSelf, "X2_USERDEFINED_SPELLCASTAT") )
        SetSpawnInCondition(NW_FLAG_SPELL_CAST_AT_EVENT);


    // **** Animation conditions ****
    // These are extra conditions you can put on creatures with ambient animations.
    // I'm not going to define local variables to turn these on (yet) because
    // they seem to be of little use.

    // * Civilized creatures interact with placeables in their area that have
    // * the tag "NW_INTERACTIVE" and "talk" to each other.
    // *
    // * Humanoid races are civilized by default, so only set this flag for
    // * monster races that you want to behave the same way.
    // SetAnimationCondition(NW_ANIM_FLAG_IS_CIVILIZED);

    // * If this flag is set, this creature will constantly be acting.
    // * Otherwise, creatures will only start performing their ambient
    // * animations when they first perceive a player, and they will stop when
    // * the player moves away.
    // SetAnimationCondition(NW_ANIM_FLAG_CONSTANT);

    // * Civilized creatures with this flag set will randomly use a few
    // * voicechats. It's a good idea to avoid putting this on multiple
    // * creatures using the same voiceset.
    // SetAnimationCondition(NW_ANIM_FLAG_CHATTER);

    // * Creatures with _immobile_ ambient animations can have this flag set to
    // * make them mobile in a close range. They will never leave their immediate
    // * area, but will move around in it, frequently returning to their starting
    // * point.
    // *
    // * Note that creatures spawned inside interior areas that contain a
    // * waypoint with one of the tags "NW_HOME", "NW_TAVERN", "NW_SHOP" will
    // * automatically have this condition set.
    // SetAnimationCondition(NW_ANIM_FLAG_IS_MOBILE_CLOSE_RANGE);


    // Execute the original default OnSpawn script.
    ExecuteScript("nw_c2_default9", oSelf);

    // Post-spawn event
    if ( nSpecEvent & 0x02 ) // In particular, accepts 2 and 3, but not 1.
        SignalEvent(oSelf, EventUserDefined(EVENT_USER_DEFINED_POSTSPAWN));
}


// -----------------------------------------------------------------------------


// Handles transformation of an NPC into a statue.
// Intended to be called on a delay in case the petrification would
// interfere with other spawning stuff.
void MakeStatue(object oStatue)
{
    int bPlot = GetPlotFlag(oStatue);

    // Plot creatures are normally immune to petrification.
    SetPlotFlag(oStatue, FALSE);
    // Stone 'em.
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectPetrify()), oStatue);
    // Restore the plot flag.
    SetPlotFlag(oStatue, bPlot);
    // Note: I optimized the above under the assumption that most statues will be plot.
}

// Get oObject's local integer variable sVarName, then deletes that local integer.
int GetSingleUseLocalInt(object oObject, string sVarName)
{
    int nValue = GetLocalInt(oObject, sVarName);
    DeleteLocalInt(oObject, sVarName);
    return nValue;
}

// Get oObject's local string variable sVarName, then deletes that local string.
string GetSingleUseLocalString(object oObject, string sVarName)
{
    string sValue = GetLocalString(oObject, sVarName);
    DeleteLocalString(oObject, sVarName);
    return sValue;
}

