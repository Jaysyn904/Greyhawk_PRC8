//::///////////////////////////////////////////////
//:: Flame Weapon
//:: X2_S0_FlmeWeap
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
  Gives a melee weapon 1d4 fire damage +1 per caster
  level to a maximum of +10.
*/
//:://////////////////////////////////////////////
//:: Created By: Andrew Nobbs
//:: Created On: Nov 29, 2002
//:://////////////////////////////////////////////
//:: Updated by Andrew Nobbs May 08, 2003
//:: 2003-07-07: Stacking Spell Pass, Georg Zoeller
//:: 2003-07-15: Complete Rewrite to make use of Item Property System
//::
//:: DM Nocturne: use GetTargettedWeapon from wog_wpn_inc
//:: DM Nocturne: remove 2x multiplier and use HoursToSeconds instead of TurnsToSeconds for duration

#include "x2_inc_spellhook"
#include "wog_wpn_inc"


void AddFlamingEffectToWeapon(object oTarget, float fDuration, int nCasterLevel)
{
    // If the spell is cast again, any previous itemproperties matching are removed.
    wog_AddTempItemProp(oTarget, ItemPropertyOnHitCastSpell(124,nCasterLevel), fDuration);
    wog_AddTempItemProp(oTarget, ItemPropertyVisualEffect(ITEM_VISUAL_FIRE), fDuration, TRUE);
}

void main()
{
    /*
      Spellcast Hook Code
      Added 2003-07-07 by Georg Zoeller
      If you want to make changes to all spells,
      check x2_inc_spellhook.nss to find out more

    */
    if (!X2PreSpellCastCode())
    {
        // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell
        return;
    }
    // End of Spell Cast Hook


    //Declare major variables
    effect eVis = EffectVisualEffect(VFX_IMP_PULSE_FIRE);
    effect eDur = EffectVisualEffect(VFX_DUR_CESSATE_POSITIVE);
    int nCasterLvl = GetCasterLevel(OBJECT_SELF);
    int nDuration = nCasterLvl;
    int nMetaMagic = GetMetaMagicFeat();

    //Limit nCasterLvl to 10, so it max out at +10 to the damage.
    if(nCasterLvl > 10)
    {
        nCasterLvl = 10;
    }

    if (nMetaMagic == METAMAGIC_EXTEND)
    {
        nDuration = nDuration * 2; //Duration is +100%
    }

    //object oMyWeapon   =  IPGetTargetedOrEquippedMeleeWeapon();
    object oMyWeapon = GetTargetedOrEquippedWeapon(WEAPON_TYPE_DAMAGING);

    if(GetIsObjectValid(oMyWeapon) )
    {
        object oPossessor = GetItemPossessor(oMyWeapon);
        SignalEvent(oPossessor, EventSpellCastAt(OBJECT_SELF, GetSpellId(), FALSE));

        if ( nDuration > 0 )
        {
            float fDuration = HoursToSeconds(nDuration);
            // haaaack: store caster level on item for the on hit spell to work properly
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oPossessor);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eDur, oPossessor, fDuration);
            AddFlamingEffectToWeapon(oMyWeapon, fDuration, nCasterLvl);
         }
    }
    else
        FloatingTextStrRefOnCreature(83615, OBJECT_SELF);
}
