//::///////////////////////////////////////////////
//:: Summon Huge Elemental
//:: x0_s3_summonelem
//:: Copyright (c) 2002 Floodgate Entertainment
//:://////////////////////////////////////////////
/*
    This spell is used for the various elemental-summoning
    items.
    It does not consider metamagic as it is only used for
    item properties.

    The exact creature can be overridden by local strings
    on the item casting this spell. Put the ResRef of the
    desired creature in whichever of the following is
    appropriate (if not set, the default will be used):
        X1_SUMMON_AIR
        X1_SUMMON_EARTH
        X1_SUMMON_FIRE
        X1_SUMMON_WATER
    Have fun. --TK
*/
//:://////////////////////////////////////////////
//:: Created By: Nathaniel Blumberg
//:: Created On: 12/13/02
//:://////////////////////////////////////////////
//:: Latest Update: Andrew Nobbs April 9, 2003

#include "prc_inc_spells"

void main()
{
    // Level 1: Air elemental
    // Level 2: Water elemental
    // Level 3: Earth elemental
    // Level 4: Fire elemental

    //Declare major variables
    object oCaster = OBJECT_SELF;
    object oCastItem = PRCGetSpellCastItem();
    int nLevel = PRCGetCasterLevel(oCaster);
    string sType;
    string sResRef;
    float fDuration = 606.0; // Ten turns + one round

    // All four summoning properties call this spell, but with different caster
    // levels. Convert the caster level to an element.
    switch ( nLevel )
    {
        case 5: sType = "AIR";   break;
        case 6: sType = "WATER"; break;
        case 7: sType = "EARTH"; break;
        case 8: sType = "FIRE";  break;
    }

    // Figure out which creature to summon.
    sResRef = GetLocalString(oCastItem, "X1_SUMMON_" + sType);
    if ( sResRef == "" )
        sResRef = "X1_S_" + sType + "SMALL";

    // 0.5 sec delay between VFX and creature creation
    effect eSummon = EffectSummonCreature(sResRef, VFX_FNF_SUMMON_MONSTER_3, 0.5);

    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, PRCGetSpellTargetLocation(), fDuration);
}
