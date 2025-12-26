//::///////////////////////////////////////////////
//:: x2_s1_shadow
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    The shadow gets  special strength drain
    attack, once per round.

    The shifter's spectre form can use this ability
    but is not as effective as a real shadow?
*/
//:://////////////////////////////////////////////

#include "prc_inc_spells"
//#include "x0_i0_spells"


// Wrapper function to be called on a delay.
void ApplyShadow(int nDamage, object oTarget)
{
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        EffectAbilityDecrease(ABILITY_STRENGTH, nDamage),
                        oTarget);
}


// Handles the impact of the strength-draining touch attack.
void DoShadowHit(object oTarget)
{
    if ( GetIsImmune(oTarget, IMMUNITY_TYPE_ABILITY_DECREASE) )
    {
        // Oops. No effect. Give a little visual indicator.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_HIT_NEGATIVE), oTarget);
        // Remember this tidbit. (Used in x2_ai_shadow.)
        SetLocalInt(OBJECT_SELF, "SHADOW_COMBAT_IMMUNE_" + ObjectToString(oTarget), TRUE);
    }
    else
    {
        int nDamage = d6();
        int nTargetStrength = GetAbilityScore(oTarget, ABILITY_STRENGTH);

        // See if the strength damage exceeds current strength.
        // (Also must be hardcore rules.)
        // BioWare notes indicated that PC (shifter) attacks should be exempted,
        // but there's no code to support that.
        if ( nTargetStrength <= nDamage  &&  GetGameDifficulty() >= GAME_DIFFICULTY_CORE_RULES )
        {
            FloatingTextStrRefOnCreature(84482, oTarget, FALSE); // "The shadow has reduced your strength to 0. You are dead."
            // Kill the target.
            int nHitPoints = GetCurrentHitPoints(oTarget) + 50;  // Really dead, not just dying.
            effect eHitDamage = EffectDamage(nHitPoints, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_PLUS_TWENTY);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eHitDamage, oTarget);
        }
        else
        {
            FloatingTextStrRefOnCreature(84483, oTarget, FALSE); // "Your strength has been lowered!"
            // Drain strength. On delay to sever its connection to the spell,
            // which allows the effects to stack.
            DelayCommand(0.1, ApplyShadow(nDamage, oTarget));
        }
        // Visual flair.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_NEGATIVE_ENERGY), oTarget);
    }
}


// ---------------------------------------------------------
void main()
{
    object oEnemy = PRCGetSpellTargetObject();

    // Perform a melee touch attack.
    int nAttack = TouchAttackMelee(oEnemy, TRUE);

    // Handle a hit.
    if ( nAttack > 0 )
        DoShadowHit(oEnemy);
}

