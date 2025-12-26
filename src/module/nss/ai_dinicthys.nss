//::///////////////////////////////////////////////
//:: ai_dinicthys
//:://////////////////////////////////////////////
/*
    Gives a dinicthys the "swallow alive" ability.
*/
//:://////////////////////////////////////////////
//:: Created For: World of Greyhawk
//:://////////////////////////////////////////////


#include "tk_inc_water"
#include "x2_inc_switches"
#include "nw_i0_generic"
#include "nw_i0_spells"


// Performs an attempt to swallow alive.
void DoGulpAttack(object oEnemy);


void main()
{
    // For run-time efficiency.
    object oSelf = OBJECT_SELF;

    // A mini-timestamp used in case the command to clear a flag gets lost.
    // This timestamp is 1-based (goes from 1 to 60).
    int nCurTime = GetTimeSecond() + 1;

    // Prevent stacking of actions.
    int nFlagTime = GetLocalInt(oSelf, "SPECIAL_COMBAT_AI_RUNNING");
    if ( nCurTime < nFlagTime )
        // Adjust for wrap-around.
        nFlagTime -= 60;
    // Only respect flags younger than one round (six seconds) old.
    if ( nCurTime < nFlagTime + 6 )
        // Already made a touch attack this round.
        return;
    // Clear the flag.
    SetLocalInt(oSelf, "SPECIAL_COMBAT_AI_RUNNING", -6);

    // Determine who to attack.
    object oEnemy = GetLocalObject(oSelf, "X2_NW_I0_GENERIC_INTRUDER");
    if ( !GetIsObjectValid(oEnemy) )
        oEnemy = GetNearestSeenEnemy(oSelf);
    // If no target found, fall down to the default AI.
    if ( !GetIsObjectValid(oEnemy) )
        return;

    // Check range.
    if ( GetDistanceToObject(oEnemy) > 9.0 )
        // Fall down to default AI.
        return;

    // Handle this round.
    SetCreatureOverrideAIScriptFinished();
    DoGulpAttack(oEnemy);
    // Prevent double-firings in a single round.
    SetLocalInt(oSelf, "SPECIAL_COMBAT_AI_RUNNING", nCurTime);
}


// Performs an attempt to swallow alive.
void DoGulpAttack(object oEnemy)
{
    // Give the fish some nice animations to do.
    ClearAllActions();
    ActionCastFakeSpellAtObject(769, oEnemy); // Shadow attack -- it performs an attack animation.
    ActionDoCommand(ActionAttack(oEnemy));

    // Perform a touch attack (so we can detect criticals).
    int nAttack = TouchAttackMelee(oEnemy);
    if ( nAttack == 1 )
        // Regular hit.
        DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                              EffectDamage(d4(5) + GetAbilityModifier(ABILITY_STRENGTH), DAMAGE_TYPE_SLASHING),
                                              oEnemy));
    else if ( nAttack > 1 )
    {
        // Gulp! Swallowed whole!
        DelayCommand(0.9,
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), GetLocation(oEnemy)));

        if ( !GetIsPC(oEnemy) )
            // NPCs are simply killed.
            DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                                  SupernaturalEffect(EffectDeath()),
                                                  oEnemy));
        else
        {
            // Release henchmen (if any).
            object oAssoc = GetHenchman(oEnemy);
            while ( oAssoc != OBJECT_INVALID )
            {
                // Release the henchman and keep it from following.
                RemoveHenchman(oEnemy, oAssoc);
                AssignCommand(oAssoc, ClearAllActions());
                // Get the new first henchman.
                oAssoc = GetHenchman(oEnemy);
            }
            // Release dominated creature.
            oAssoc = GetAssociate(ASSOCIATE_TYPE_DOMINATED, oEnemy);
            RemoveSpecificEffect(EFFECT_TYPE_DOMINATED, oAssoc);
            AssignCommand(oAssoc, ClearAllActions());
            // Kill other associates. (They think the PC is dead.)
            effect eDeath = SupernaturalEffect(EffectDeath());
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, GetAssociate(ASSOCIATE_TYPE_FAMILIAR, oEnemy));
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION, oEnemy));
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, GetAssociate(ASSOCIATE_TYPE_SUMMONED, oEnemy));

            // Send the PC to the belly of the beast.
            SetLocalLocation(oEnemy, "LOC_SWALLOWED_PC", GetLocation(OBJECT_SELF));
            SetWater2Water(oEnemy);
            AssignCommand(oEnemy, ClearAllActions());
            AssignCommand(oEnemy, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectCutsceneImmobilize(), oEnemy, 0.9));
            AssignCommand(oEnemy, DelayCommand(1.0, JumpToObject(GetWaypointByTag("WP_Stomach"))));
        }
    }//else if (critical hit)
}

