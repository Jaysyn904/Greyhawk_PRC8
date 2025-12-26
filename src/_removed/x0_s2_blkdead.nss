//::///////////////////////////////////////////////
//:: x0_s2_blkdead
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Level 3 - 6:  Summons Ghast
    Level 7 - 10: Doom Knight
*/
//:://////////////////////////////////////////////
//:: Created By:
//:: Created On:
//:://////////////////////////////////////////////

void main()
{

    int nLevel = GetLevelByClass(CLASS_TYPE_BLACKGUARD, OBJECT_SELF);
    float fDelay = 3.0;
    int nDuration = nLevel;
    effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);
    string sResRef = "";
    object oBook = GetItemPossessedBy(OBJECT_SELF, "libramofnecroman");
    if ( oBook != OBJECT_INVALID )
    {
        sResRef = GetLocalString(oBook, "undead2");
    }

    if ( sResRef == "" )
    {
        if (nLevel >= 7)
            sResRef = "NW_S_DOOMKGHT";
        else
            sResRef = "NW_S_GHAST";
    }
    effect eSummon = EffectSummonCreature(sResRef);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eVis, GetSpellTargetLocation());
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, GetSpellTargetLocation(), HoursToSeconds(nDuration));
}
