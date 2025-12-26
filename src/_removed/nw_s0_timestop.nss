//::///////////////////////////////////////////////
//:: Time Stop
//:: NW_S0_TimeStop.nss
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    All persons in the Area are frozen in time
    except the caster.
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Jan 7, 2002
//:://////////////////////////////////////////////

//#include "wm_include"
//void main()
//{
//    if (WildMagicOverride()) { return; }
    //Declare major variables
//    location lTarget = GetSpellTargetLocation();
//    effect eVis = EffectVisualEffect(VFX_FNF_TIME_STOP);
//    effect eTime = EffectTimeStop();
//    int nRoll = 1 + d4();

    //Fire cast spell at event for the specified target
//    SignalEvent(OBJECT_SELF, EventSpellCastAt(OBJECT_SELF, SPELL_TIME_STOP, FALSE));

    //Apply the VFX impact and effects
//    DelayCommand(0.75, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eTime, OBJECT_SELF, 9.0));
//    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, lTarget);
//}

//GhostNWN - AoE Timestop script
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
    // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run
    //this spell
        return;
    }
// End of Spell Cast Hook

    //Declare major variables
    object oArea = GetArea(OBJECT_SELF);
    object oLoop = GetFirstObjectInArea(oArea);
    location lTarget = GetLocation(OBJECT_SELF);
    effect eVis = EffectVisualEffect(VFX_FNF_TIME_STOP);
    effect eVis2 =
SupernaturalEffect(EffectVisualEffect(VFX_DUR_FREEZE_ANIMATION));
    effect eHold = SupernaturalEffect(EffectCutsceneParalyze());
    eHold = EffectLinkEffects(eVis2, eHold);

    while (GetIsObjectValid(oLoop))
    {
        if (oLoop != OBJECT_SELF)
        {
            if (GetObjectType(oLoop) == OBJECT_TYPE_CREATURE)
            {
              DelayCommand(0.75, ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
eHold, oLoop, 12.0));
            }
        }
        oLoop = GetNextObjectInArea(oArea);
    }

    //Fire cast spell at event for the specified target
    SignalEvent(OBJECT_SELF, EventSpellCastAt(OBJECT_SELF, SPELL_TIME_STOP,
FALSE));
    //Apply the VFX impact and effects
    DelayCommand(0.75, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis,
lTarget));
}

