//::///////////////////////////////////////////////
//:: Summon Undead
//:: X2_S2_SumUndead
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
     The level of the Pale Master determines the
     type of undead that is summoned.
*/
//:://////////////////////////////////////////////
//:: Created By: Andrew Nobbs
//:: Created On: Feb 05, 2003
//:: Updated By: Georg Zoeller, Oct 2003
//:://////////////////////////////////////////////

void PMUpgradeSummon(object oSelf, string sScript)
{
    object oSummon = GetAssociate(ASSOCIATE_TYPE_SUMMONED,oSelf);
    ExecuteScript ( sScript, oSummon);
}

void main()
{
    //Declare major variables
    int nCasterLevel = GetLevelByClass(CLASS_TYPE_PALEMASTER,OBJECT_SELF);
    int nDuration = 14 + nCasterLevel;
    effect eVis;
    string sResRef = "";
    object oBook = GetItemPossessedBy(OBJECT_SELF, "libramofnecroman");
    if ( oBook != OBJECT_INVALID )
    {
        sResRef = GetLocalString(oBook, "undead4");
    }

    if ( sResRef == "" )
    {
    //effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);

    //Summon the appropriate creature based on the summoner level
        if (nCasterLevel <= 5)
            {
                //Ghoul
                sResRef = "sogsumghoul001";
                effect eVis = EffectVisualEffect(VFX_IMP_HARM);
            }
        else if (nCasterLevel == 6)
            {
                //Shadow
                sResRef = "wogsumshadow002";
                effect eVis = EffectVisualEffect(VFX_IMP_HARM);
            }
        else if (nCasterLevel == 7)
            {
                //Ghast
                sResRef = "wogsumghoul001";
                effect eVis = EffectVisualEffect(VFX_IMP_HARM);
            }
        else if (nCasterLevel == 8)
            {
                //Wight
                sResRef = "wogsumwight002";
                effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
            }
        else if (nCasterLevel >= 9)
            {
                //Wraith
                sResRef = "wogsumwraith001";
                effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
            }
    }
    effect eSummon = EffectSummonCreature(sResRef);
    //Apply the VFX impact and summon effect
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,EffectVisualEffect(VFX_FNF_LOS_EVIL_10),GetSpellTargetLocation());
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


