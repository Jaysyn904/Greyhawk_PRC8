//::///////////////////////////////////////////////
//:: Summon Greater Undead
//:: X2_S2_SumGrUnd
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
     2003-10-03 - GZ: Added Epic Progression
     The level of the Pale Master determines the
     type of undead that is summoned.

     Level 9 <= Mummy Warrior
     Level 10 <= Spectre
     Level 12 <= Vampire Rogue
     Level 14 <= Bodak
     Level 16 <= Ghoul King
     Level 18 <= Vampire Mage
     Level 20 <= Skeleton Blackguard
     Level 22 <= Lich
     Level 24 <= Lich Lord
     Level 26 <= Alhoon
     Level 28 <= Elder Alhoon
     Level 30 <= Lesser Demi Lich

     Lasts 14 + Casterlevel rounds
*/
//:://////////////////////////////////////////////
//:: Created By: Andrew Nobbs
//:: Created On: Feb 05, 2003
//:://////////////////////////////////////////////

void PMUpgradeSummon(object oSelf, string sScript)
{
    object oSummon = GetAssociate(ASSOCIATE_TYPE_SUMMONED,oSelf);
    ExecuteScript ( sScript, oSummon);
}

void main()
{

    int nCasterLevel = GetLevelByClass(CLASS_TYPE_PALEMASTER,OBJECT_SELF);
    int nDuration = 14 + nCasterLevel;
    effect eVis;
    string sResRef = "";
    object oBook = GetItemPossessedBy(OBJECT_SELF, "libramofnecroman");
    if ( oBook != OBJECT_INVALID )
    {
        sResRef = GetLocalString(oBook, "undead5");
    }

    if ( sResRef == "" )
    {

    //--------------------------------------------------------------------------
    // Summon the appropriate creature based on the summoner level
    //--------------------------------------------------------------------------
        if (nCasterLevel >= 30)
        {
            // * Demi Lich
            sResRef = "wogsumdemilich02";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 28)
        {
            // * Mega Alhoon
            sResRef = "wogsumeldalh001";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 26)
        {
            // * Alhoon
            sResRef = "wogsummindflay05";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 24)
        {
            // * Lich
            sResRef = "wogsumlichboss02";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 22)
        {
            // * Lich
            sResRef = "wogsumlich004";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 20)
        {
            // * Skeleton Blackguard
            sResRef = "wogsumskelbg002";
            effect eVis = EffectVisualEffect(VFX_IMP_HARM);
        }
        else if (nCasterLevel >= 18)
        {
            // * Vampire Mage
            sResRef = "wogsumwizvamp4";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 16)
        {
            // * Ghoul King
            sResRef = "wogsumghoulking1";
            effect eVis = EffectVisualEffect(VFX_IMP_HARM);
        }
        else if (nCasterLevel >= 14)
        {
            // * Greater Bodak
            sResRef = "wogsumbodak001";
            effect eVis = EffectVisualEffect(VFX_IMP_HARM);
        }
        else if (nCasterLevel >= 12)
        {
            // * Vampire Rogue
            sResRef = "wogsumvampire003";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else if (nCasterLevel >= 10)
        {
            sResRef = "wogsumspectre001";
            effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
        }
        else
        {
            // * Mummy
            sResRef = "wogsummumfight01";
            effect eVis = EffectVisualEffect(VFX_IMP_HARM);
        }
    }
    effect eSummon = EffectSummonCreature(sResRef);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,EffectVisualEffect(VFX_FNF_LOS_EVIL_10),GetSpellTargetLocation());
    //Apply the VFX impact and summon effect
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eVis, GetSpellTargetLocation());
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, GetSpellTargetLocation(), HoursToSeconds(nDuration));

    // * If the character has a special pale master item equipped (variable set via OnEquip)
    // * run a script on the summoned monster.
    string sScript = GetLocalString(OBJECT_SELF,"X2_S_PM_SPECIAL_ITEM");
    if (sScript != "")
    {
        object oSelf = OBJECT_SELF;
        DelayCommand(1.0,PMUpgradeSummon(oSelf,sScript));
    }
}





