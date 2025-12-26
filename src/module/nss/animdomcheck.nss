//::///////////////////////////////////////////////
//:: FileName animdomcheck
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 3/14/2007 8:56:23 AM
//:://////////////////////////////////////////////
#include "prc_class_const"

int StartingConditional()
{
    int iPassed = 0;
    object oPC = GetPCSpeaker();
    if((GetLevelByClass(CLASS_TYPE_CLERIC, oPC) >= 17) && (GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, oPC)))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_DRUID, oPC) >= 17))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_SHAMAN, oPC) >= 17))
        iPassed = 1;	
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) >= 17)&& (GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, oPC)))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) >= 18)&& (GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, oPC)))
        iPassed = 1;
    if(iPassed == 0)
        return FALSE;

    return TRUE;
}
