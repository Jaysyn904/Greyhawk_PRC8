//::///////////////////////////////////////////////
//:: Animate Dead
//::///////////////////////////////////////////////
//:: Animate Dead
//:: NW_S0_AnimDead.nss
//:://////////////////////////////////////////////
/*
    Summons a powerful skeleton or zombie depending
    on caster level.
*/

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


    //Declare major variables
    int nMetaMagic = GetMetaMagicFeat();
    int nCasterLevel = GetCasterLevel(OBJECT_SELF);
    int nDuration = GetCasterLevel(OBJECT_SELF);
    nDuration = 24;
    //effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);

    //Metamagic extension if needed
    if (nMetaMagic == METAMAGIC_EXTEND)
    {
        nDuration = nDuration * 2;  //Duration is +100%
    }
    string sResRef = "";
    object oBook = GetItemPossessedBy(OBJECT_SELF, "libramofnecroman");
    if ( oBook != OBJECT_INVALID )
    {
        sResRef = GetLocalString(oBook, "undead1");
    }

    if ( sResRef == "" )
    {
        //Summon the appropriate creature based on the summoner level
        if (nCasterLevel <= 5)
        {
            //Tyrant Fog Zombie
            sResRef = "wogsumzombtyr001";
        }
        else if ((nCasterLevel >= 6) && (nCasterLevel <= 9))
        {
            //Skeleton Warrior
            sResRef = "wogsumskelwar002";
        }
        else
        {
            //Skeleton Chieftain
            sResRef = "wogsumskelchief1";
        }
    }
    //Apply the summon visual and summon the two undead.
        //ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetSpellTargetLocation());
    effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
    effect eSummon = EffectSummonCreature(sResRef);
    //Apply the VFX impact and summon effect
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eVis, GetSpellTargetLocation());
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, GetSpellTargetLocation(), HoursToSeconds(nDuration));
}

