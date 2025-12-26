//::///////////////////////////////////////////////
//:: Summon Creature Series
//:: NW_S0_Summon
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Carries out the summoning of the appropriate
    creature for the Summon Monster Series of spells
    1 to 9
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Jan 8, 2002
//:://////////////////////////////////////////////

#include "x2_inc_spellhook"
//::////////////////////////////////////////////////////////////////////////////

effect GetSummonEffect(int nSpellID);

//::////////////////////////////////////////////////////////////////////////////
void main()
{
  // If code within the PreSpellCastHook reports FALSE, do not run this spell.
  if (!X2PreSpellCastCode()) { return; }

  // Determine base duration.
  object oMod  = GetModule();
  int nLevel   = GetCasterLevel(OBJECT_SELF);
  int nSummon  = GetLocalInt(oMod, "SUMMONTIME");
  int nDuration;
  if (nSummon > 0)
    { nDuration = (((nLevel * nSummon) + 2)+10); }
  else
    { nDuration = 24; }

  // Check for Meta-Magic extend.
  int nMetaMagic = GetMetaMagicFeat();
  if (nMetaMagic == METAMAGIC_EXTEND)
    { nDuration = (nDuration*2); }

  // Apply the VFX impact and summon effect.
  int nSpellID   = GetSpellId();
  effect eSummon = GetSummonEffect(nSpellID);
  location lLoc  = GetSpellTargetLocation();
  float fDuration;
  if (nSummon > 0)
    { fDuration = RoundsToSeconds(nDuration); }
  else
    { fDuration = HoursToSeconds(nDuration); }

  ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, lLoc, fDuration);
}
//::////////////////////////////////////////////////////////////////////////////
effect GetSummonEffect(int nSpellID)
{
    // Set the visual effect constant based on the spell being cast.
    int nFNF_Effect;
    switch ( nSpellID )
    {
        case SPELL_SUMMON_CREATURE_I:
        case SPELL_SUMMON_CREATURE_II:
        case SPELL_SUMMON_CREATURE_III:
                nFNF_Effect = VFX_FNF_SUMMON_MONSTER_1;
                break;

        case SPELL_SUMMON_CREATURE_IV:
        case SPELL_SUMMON_CREATURE_V:
        case SPELL_SUMMON_CREATURE_VI:
                nFNF_Effect = VFX_FNF_SUMMON_MONSTER_2;
                break;

        case SPELL_SUMMON_CREATURE_VII:
        case SPELL_SUMMON_CREATURE_VIII:
        case SPELL_SUMMON_CREATURE_IX:
                nFNF_Effect = VFX_FNF_SUMMON_MONSTER_3;
                break;
    }


    // Set the power level based on the spell ID.
    int nPowerLevel;
    switch ( nSpellID )
    {
        case SPELL_SUMMON_CREATURE_I:    nPowerLevel = 1; break;
        case SPELL_SUMMON_CREATURE_II:   nPowerLevel = 2; break;
        case SPELL_SUMMON_CREATURE_III:  nPowerLevel = 3; break;
        case SPELL_SUMMON_CREATURE_IV:   nPowerLevel = 4; break;
        case SPELL_SUMMON_CREATURE_V:    nPowerLevel = 5; break;
        case SPELL_SUMMON_CREATURE_VI:   nPowerLevel = 6; break;
        case SPELL_SUMMON_CREATURE_VII:  nPowerLevel = 7; break;
        case SPELL_SUMMON_CREATURE_VIII: nPowerLevel = 8; break;
        case SPELL_SUMMON_CREATURE_IX:   nPowerLevel = 9; break;
    }
    // Power level is increased for those with the animal domain.
    if( GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER)||GetHasFeat(FEAT_NATURE_SENSE))
        nPowerLevel++;


    // Set the ResRef of the creature to summon based on the power level.
    string sResRef = "";
    object oBook = GetItemPossessedBy(OBJECT_SELF, "bookofsummons");

    // Try to get the resref from the Book of Summons.
    if ( oBook != OBJECT_INVALID )
        sResRef = GetLocalString(oBook, "summons" + IntToString(nPowerLevel));

    if ( sResRef == "" )
        // Either no Book of Summons, or variable not set.
        switch ( nPowerLevel )
        {
            case 1: sResRef = "NW_S_BADGERDIRE"; break;
            case 2: sResRef = "NW_S_BOARDIRE";   break;
            case 3: sResRef = "NW_S_WOLFDIRE";   break;
            case 4: sResRef = "wog_spidswrd001";   break;
            case 5: sResRef = "wog_beardire001";   break;
            case 6: sResRef = "WoG_DIRETIGER001";  break;
            case 7: switch ( d4() )
                    {
                        case 1: sResRef = "wog_s_airhuge001";   break;
                        case 2: sResRef = "WoG_S_WATERHUGE"; break;
                        case 3: sResRef = "WoG_S_FIREHUGE";  break;
                        case 4: sResRef = "WoG_S_EARTHHUGE"; break;
                    }
                    break;
            case 8: switch ( d4() )
                    {
                        case 1: sResRef = "wog_airgreat001";   break;
                        case 2: sResRef = "wog_watergreat"; break;
                        case 3: sResRef = "wog_firegreat001";  break;
                        case 4: sResRef = "wog_earthgreat"; break;
                    }
                    break;
            case 9: switch ( d4() )
                    {
                        case 1: sResRef = "WoG_S_AIRELDER";   break;
                        case 2: sResRef = "WoG_S_WATELDER"; break;
                        case 3: sResRef = "WoG_S_FIREELDER";  break;
                        case 4: sResRef = "WoG_S_EARTHELD"; break;
                    }
                    break;
            case 10: switch ( d4() )
                    {
                        case 1: sResRef = "wog_s_airelder01"; break;
                        case 2: sResRef = "wog_s_waterpr001"; break;
                        case 3: sResRef = "wog_s_fireprn001";  break;
                        case 4: sResRef = "WoG_S_EARTHPRINCE"; break;
                    }
        }
    return EffectSummonCreature(sResRef, nFNF_Effect);
}
//::////////////////////////////////////////////////////////////////////////////
//::////////////////////////////////////////////////////////////////////////////
