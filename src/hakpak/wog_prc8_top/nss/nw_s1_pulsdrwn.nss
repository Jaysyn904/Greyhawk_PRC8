//::///////////////////////////////////////////////
//:: Pulse Drown
//:: NW_S1_PulsDrwn
//:://////////////////////////////////////////////
/*
    Allows a water elemental to fill an enemies
    lungs with water drowning them over the next
    several rounds.

    Unlike the BioWare version, this does not damage
    the elemental. (Also different is that the
    drowning occurs as damage over several rounds,
    rather than a simple save-or-die.)
*/
//:://////////////////////////////////////////////
//:: Created For: World of Greyhawk
//:://////////////////////////////////////////////

#include "prc_inc_spells"
#include "tk_inc_water"
#include "NW_I0_SPELLS"
#include "wm_include"


// Handles the per-round aspects of the spell: saving throw, damage, and
// triggering the next round (pseudo-heartbeat).
void RunDrownImpact(int nSecondsRemaining, object oTarget, int nDifficulty);

void main()
{
    // Wild magic can change what happens.
    if ( WildMagicOverride() )
        return;

    // Declare major variables
    object oSelf = OBJECT_SELF;
    location lTarget = GetLocation(oSelf);
    int nMyHitDice = GetHitDice(oSelf);
    int nDifficulty = nMyHitDice + 10;
    int nMaxTargets = nMyHitDice/4;
    int nNumSeconds = (6*nMaxTargets) - 1; // i.e. HD/4 rounds, minus a second for the initial delay.
    int nTargetCount = 0;

    if ( nMaxTargets < 1 )
        nMaxTargets = 1;

    // Pulse visual
    effect eImpact = EffectVisualEffect(VFX_IMP_PULSE_WATER);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eImpact, oSelf);

    // Loop through targets.
    object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, lTarget);
    while ( oTarget != OBJECT_INVALID  &&  nTargetCount < nMaxTargets )
    {
        // NOTE: The targeting has been changed to be party-friendly so that
        //       nMaxTargets does not inadvertantly exclude all hostile targets.
        if ( GetIsReactionTypeHostile(oTarget)  &&  oTarget != oSelf  &&  !GetIsDead(oTarget) )
        {
            // Valid target; fire the spell
            SignalEvent(oTarget, EventSpellCastAt(oSelf, SPELLABILITY_PULSE_DROWN));
            DelayCommand(1.0, RunDrownImpact(nNumSeconds, oTarget, nDifficulty));
            ++nTargetCount;
        }
        oTarget = GetNextObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, lTarget);
    }
}


// Handles the per-round aspects of the spell: saving throw, damage, and
// triggering the next round (pseudo-heartbeat).
void RunDrownImpact(int nSecondsRemaining, object oTarget, int nDifficulty)
{
    // Death cures all.
    if ( GetIsDead(oTarget) )
        return;

    // The death check occurs every second, but the actual impact is only
    // every round (6 seconds, on the multiples of 6 including 0).
    if ( nSecondsRemaining % 6 == 0 )
    {
        if ( !PRCMySavingThrow(SAVING_THROW_FORT, oTarget, nDifficulty) )
        {
            // Check if the target is affected by drowning.
            if ( !NeedsToBreathe(oTarget) )
                SendMessageToPC(oTarget, "Water probes your insides.");

            else if ( CanBreatheWater(oTarget) )
                SendMessageToPC(oTarget, "Water pushes into your lungs.");

            else
            {
                SendMessageToPC(oTarget, "Water fills your lungs.");
                // Roll damage
                effect eDam = EffectDamage(d4(nDifficulty/4));
                effect eVis = EffectVisualEffect(VFX_IMP_POISON_S);
                ApplyEffectToObject(DURATION_TYPE_INSTANT, eDam, oTarget);
                ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oTarget);
            }
        }
        else {
            SendMessageToPC(oTarget, "Drowning water has been expelled.");
            // Cured!
            nSecondsRemaining = 0;
        }
    }

    // Trigger the next pseudo-beat, if any are left.
    if ( nSecondsRemaining > 0)
        DelayCommand(1.0, RunDrownImpact(nSecondsRemaining - 1, oTarget, nDifficulty));
}

