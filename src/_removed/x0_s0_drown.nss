//::///////////////////////////////////////////////
//:: Drown
//:: [X0_S0_Drown.nss]
//:: Copyright (c) 2002 Bioware Corp.
//:://////////////////////////////////////////////
/*
    if the creature fails a FORT throw.
    Does not work against Undead, Constructs, or Elementals.

January 2003:
 - Changed to instant kill the target.
May 2003:
 - Changed damage to 90% of current HP, instead of instant kill.

*/
//:://////////////////////////////////////////////
//:: Created By: Brent
//:: Created On: July 26 2002
//:://////////////////////////////////////////////
//:: Last Update By: Andrew Nobbs May 01, 2003

#include "tk_inc_water"
#include "NW_I0_SPELLS"
#include "x2_inc_spellhook"

void main()
{

    /*
      Spellcast Hook Code
      Added 2003-06-20 by Georg
      If you want to make changes to all spells,
      check x2_inc_spellhook.nss to find out more
    */
    if (!X2PreSpellCastCode())
    {
        // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not
        // run this spell
        return;
    }
    // End of Spell Cast Hook


    // Declare major variables.
    object oTarget = GetSpellTargetObject();
    object oCaster = OBJECT_SELF;

    // Exclude friendly targets.
    if ( GetIsReactionTypeFriendly(oTarget) )
        return;

    // Fire cast spell at event for the specified target.
    SignalEvent(oTarget, EventSpellCastAt(oCaster, 437));
    // Make SR Check.
    if ( MyResistSpell(oCaster, oTarget) )
        return;

    // Target is affected. Check to see what actually happens to the target.
    if ( !NeedsToBreathe(oTarget)  ||  CanBreatheWater(oTarget) )
        SendMessageToPC(oCaster, GetName(oTarget) + " suffers no ill effects from a breath of water.");

    // Make a fortitude save.
    else if ( !MySavingThrow(SAVING_THROW_FORT, oTarget, GetSpellSaveDC()) )
    {
        int nDam = GetCurrentHitPoints(oTarget) * 9 / 10;
        effect eDam = EffectDamage(nDam, DAMAGE_TYPE_BLUDGEONING);
        effect eVis = EffectVisualEffect(VFX_IMP_FROST_S);
        //Apply the VFX impact and damage effect
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oTarget);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eDam, oTarget);
    }
}





