//::////////////////////////////////////////////////////////////////////////////
//:: Find Traps
//:: NW_S0_FindTrap
//:: Copyright (c) 2001 Bioware Corp.
//::////////////////////////////////////////////////////////////////////////////
/*
    - Finds and removes all traps within 30m.
    - Caster level + d20 vs the trap disarm

      Fail    - Trap detected
      Success - Trap disabled
*/
//::////////////////////////////////////////////////////////////////////////////
//:: Created By : Preston Watamaniuk
//:: Created On : Oct 29, 2001
//:: Modified By: Sir Elric
//:: Modified On: 15th April, 2006
//::////////////////////////////////////////////////////////////////////////////

#include "x2_inc_spellhook"

void main()
{

/*
  Spellcast Hook Code
  Added 2003-06-23 by GeorgZ
  If you want to make changes to all spells,
  check x2_inc_spellhook.nss to find out more

*/

    if (!X2PreSpellCastCode())
    {
    // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell
        return;
    }

// End of Spell Cast Hook


    effect eVis = EffectVisualEffect(VFX_IMP_KNOCK);
    int nCnt = 1;
    object oTrap = GetNearestObject(OBJECT_TYPE_TRIGGER | OBJECT_TYPE_DOOR | OBJECT_TYPE_PLACEABLE, OBJECT_SELF, nCnt);
    while(GetIsObjectValid(oTrap) && GetDistanceToObject(oTrap) <= 30.0)
    {
        if(GetIsTrapped(oTrap))
        {
            SetTrapDetectedBy(oTrap, OBJECT_SELF);
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetLocation(oTrap));

            object oCaster = OBJECT_SELF;
            int nDC = GetTrapDisarmDC(oTrap);
            int nLevel = GetCasterLevel(oCaster);
            int nRandom = d20()+ nLevel;
            string sTrap = GetName(oTrap);

            if(nRandom >= nDC)
            {
                if(GetObjectType(oTrap) == OBJECT_TYPE_TRIGGER)
                   SendMessageToPC(oCaster, "You have successfully disabled the " + sTrap + "");
                else
                   SendMessageToPC(oCaster, "You have successfully disabled the trap on the " + sTrap + "");

                // For respawning trap code...
                SetLocalInt(oTrap, "DISARMED_BY_SPELL", TRUE);
                DelayCommand(2.0, SetTrapDisabled(oTrap));
            }
            else
            {
                if(GetObjectType(oTrap) == OBJECT_TYPE_TRIGGER)
                   SendMessageToPC(oCaster, "You have detected " + sTrap + " but are unable to disable it");
                else
                   SendMessageToPC(oCaster, "You have detected the trap on the " + sTrap + " but are unable to disable it");
            }
        }
        nCnt++;
        oTrap = GetNearestObject(OBJECT_TYPE_TRIGGER | OBJECT_TYPE_DOOR | OBJECT_TYPE_PLACEABLE, OBJECT_SELF, nCnt);
    }
    //Declare major variables
    object oTarget = GetSpellTargetObject();
    effect eVis2 = EffectVisualEffect(VFX_IMP_IMPROVE_ABILITY_SCORE);
    int nMetaMagic = GetMetaMagicFeat();

    effect eSearch = EffectSkillIncrease(SKILL_SEARCH, 10);

    effect eDur = EffectVisualEffect(VFX_DUR_CESSATE_POSITIVE);
    effect eLink = EffectLinkEffects(eSearch, eDur);

    int nDuration = (GetCasterLevel(OBJECT_SELF)/2); // * Duration 1 turn/level
     if (nMetaMagic == METAMAGIC_EXTEND)    //Duration is +100%
    {
         nDuration = nDuration * 2;
    }

    //Fire spell cast at event for target
    SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, SPELL_AMPLIFY, FALSE));
    //Apply VFX impact and bonus effects
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis2, oTarget);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eLink, oTarget, TurnsToSeconds(nDuration));
}
