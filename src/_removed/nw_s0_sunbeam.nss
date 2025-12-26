
//::///////////////////////////////////////////////
//:: Sunbeam
//:: s_Sunbeam.nss
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
//:: All creatures in the beam are struck blind and suffer 3d6 points of damage.
//:: (A successful Reflex save negates the blindness and reduces the damage by
//:: half.)
//:: Creatures to whom sunlight is harmful or unnatural should suffer double
//:: damage, but there is no standard way to flag a creature as such.
//::
//:: Undead creatures caught within the ray are dealt 1d6 points of damage per
//:: caster level (maximum 20d6), or half damage if a Reflex save is successful.
//:: In addition, the ray should result in the total destruction of undead
//:: creatures specifically affected by sunlight if they fail their saves, but
//:: this was never implemented not mentioned in the in-game description.
//:://////////////////////////////////////////////
//:: Created By: Keith Soleski
//:: Created On: Feb 22, 2001
//:://////////////////////////////////////////////
//:: Modified By: Keith Soleski, On: March 21, 2001
//:: VFX Pass By: Preston W, On: June 25, 2001
//:://////////////////////////////////////////////
//:: Modified By: The Krit
//:: Modified On: September 1, 2008
//:://////////////////////////////////////////////


#include "X0_I0_SPELLS"
#include "x2_inc_spellhook"


void main()
{
    // Spellcast hook code
    // Added 2003-06-20 by Georg
    // If you want to make changes to all spells,
    // check x2_inc_spellhook.nss to find out more.
    if ( !X2PreSpellCastCode() )
        // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell.
        return;
    // End of spellcast hook.

    // Effect-related variables
    effect eCreatureVFX = EffectVisualEffect(VFX_IMP_SUNSTRIKE);
    effect eAreaVFX = EffectVisualEffect(VFX_FNF_SUNBEAM);
    effect eDamage; // Set for each target.
    effect eBlind = EffectLinkEffects(EffectBlindness(),
                                      EffectVisualEffect(VFX_DUR_CESSATE_NEGATIVE));
    float fBlindDuration = RoundsToSeconds(3);
    float fDelay;   // Set for each target.

    // Casting-related variables.
    location lTarget = GetSpellTargetLocation();
    int nDice;
    int nDamage;
    int nOrigDamage;
    int nMetaMagic = GetMetaMagicFeat();
    int nCasterLevel = GetCasterLevel(OBJECT_SELF);
    // Caster level is capped at 20.
    if ( nCasterLevel > 20 )
        nCasterLevel = 20;
    // Just in case... undead should never take less damage than others. --TK
    else if ( nCasterLevel < 3 )
        nCasterLevel = 3;

    // Apply the grand visual effect.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eAreaVFX, lTarget);

    // Cycle through the targets in the spell area.
    object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lTarget);
    while ( GetIsObjectValid(oTarget) )
    {
        // Make a faction check
        if ( spellsIsTarget(oTarget, SPELL_TARGET_STANDARDHOSTILE, OBJECT_SELF) )
        {
            fDelay = GetRandomDelay(1.0, 2.0);
            // Fire the "spell cast at" event for the target.
            SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, SPELL_SUNBEAM));
            // Make a SR check.
            if ( !MyResistSpell(OBJECT_SELF, oTarget, 1.0) )
            {
                // Check if the target is undead.
                if ( GetRacialType(oTarget) == RACIAL_TYPE_UNDEAD )
                    // Full damage.
                    nDice = nCasterLevel;
                else
                    // Limited damage.
                    nDice = 3;

                // Roll the damage (with metamagic checks).
                if ( nMetaMagic & METAMAGIC_MAXIMIZE )
                    nOrigDamage = 6 * nDice;
                else
                    nOrigDamage = d6(nDice);
                // Empower for +50%?
                if ( nMetaMagic & METAMAGIC_EMPOWER )
                    nOrigDamage += nOrigDamage / 2;

                // Get the adjusted damage due to reflex save and (improved) evasion.
                nDamage = GetReflexAdjustedDamage(nOrigDamage, oTarget, GetSpellSaveDC(), SAVING_THROW_TYPE_DIVINE);

                // If the reflex save failed...
                if ( nDamage == nOrigDamage  ||
                     ( nDamage > 0  &&  GetHasFeat(FEAT_IMPROVED_EVASION, oTarget) ) )
                    // ...apply blindness.
                    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eBlind, oTarget, fBlindDuration));

                // Apply the damage.
                if( nDamage > 0 )
                {
                    eDamage = EffectDamage(nDamage, DAMAGE_TYPE_DIVINE);
                    DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eCreatureVFX, oTarget));
                    DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oTarget));
                }
            }//if ( not resist spell )
        }//if ( is target )

        // Get the next target in the spell area.
        oTarget = GetNextObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lTarget);
    }//while
}
