//::///////////////////////////////////////////////
//:: Divine Might
//:: x0_s2_divmight.nss
//:: Copyright (c) 2002 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Up to (turn undead amount) per day the character may add his Charisma bonus to all
    weapon damage for a number of rounds equal to the Charisma bonus.

    MODIFIED JULY 3 2003
    + Won't stack
    + Set it up properly to give correct + to hit (to a max of +20)

    MODIFIED SEPT 30 2003
    + Made use of new Damage Constants
*/
//:://////////////////////////////////////////////
//:: Created By: Brent
//:: Created On: Sep 13 2002
//:://////////////////////////////////////////////
// Modified to work with the item property.
//#include "x0_i0_spells"
#include "prc_x2_itemprop"
#include "prc_inc_spells"

void main()
{
    object oSelf = OBJECT_SELF;
    int    bItemCast =  PRCGetSpellCastItem() != OBJECT_INVALID;

    // Tie this to turn undead uses.
    if ( !bItemCast  &&  !GetHasFeat(FEAT_TURN_UNDEAD, oSelf) )
        SpeakStringByStrRef(40550); // "This ability is tied to your turn undead ability, which has no more uses for today."

    // No stacking.
    else if ( !GetHasFeatEffect(FEAT_DIVINE_MIGHT, oSelf)  &&
              !GetHasSpellEffect(SPELL_DIVINE_MIGHT, oSelf) )
    {
        // Declare some major variables.
        object oTarget = oSelf; // Not PRCGetSpellTargetObject(), as this is self-targeting.
        effect eVis = EffectVisualEffect(VFX_IMP_SUPER_HEROISM);

        // No real effects without a positive charisma modifier.
        int nCharismaBonus = GetAbilityModifier(ABILITY_CHARISMA, oSelf);
        if ( nCharismaBonus > 0 )
        {
            // Define the "real" effect.
            int    nDamage = IPGetDamageBonusConstantFromNumber(nCharismaBonus);
            effect eDur    = EffectVisualEffect(VFX_DUR_CESSATE_POSITIVE);
            effect eDamage = EffectDamageIncrease(nDamage, DAMAGE_TYPE_DIVINE);
            // Link the visual and make this supernatural, not magical.
            eDamage = SupernaturalEffect(EffectLinkEffects(eDamage, eDur));

            // Fire the cast spell at event for the specified target.
            SignalEvent(oTarget, EventSpellCastAt(oSelf, SPELL_DIVINE_MIGHT, FALSE));

            // Apply linked effects to the target.
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eDamage, oTarget, RoundsToSeconds(nCharismaBonus));
        }
        // Apply VFX to the target.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oTarget);

        // Used up a turn undead.
        if ( !bItemCast )
            DecrementRemainingFeatUses(oSelf, FEAT_TURN_UNDEAD);
    }
}
