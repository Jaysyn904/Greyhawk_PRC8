//::///////////////////////////////////////////////
//:: FileName sumlvl2cond
//:://////////////////////////////////////////////

int StartingConditional()
{

    // Restrict based on the player's class
    int iPassed = 0;
    int iPMlevel = ((GetLevelByClass(CLASS_TYPE_PALE_MASTER, GetPCSpeaker()))/2);
    int iArcane1 = (GetLevelByClass(CLASS_TYPE_BARD, GetPCSpeaker()));
    int iArcane2 = (GetLevelByClass(CLASS_TYPE_SORCERER, GetPCSpeaker()));
    int iArcane3 = (GetLevelByClass(CLASS_TYPE_WIZARD, GetPCSpeaker()));

    if(GetLevelByClass(CLASS_TYPE_CLERIC, GetPCSpeaker()) >= 3)
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_DRUID, GetPCSpeaker()) >= 1))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_WIZARD, GetPCSpeaker()) >= 3))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_SORCERER, GetPCSpeaker()) >= 4))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_BARD, GetPCSpeaker()) >= 4))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_RANGER, GetPCSpeaker()) >= 8))
        iPassed = 1;
    if((iPassed == 0) && (GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, GetPCSpeaker())) && (GetLevelByClass(CLASS_TYPE_CLERIC, GetPCSpeaker()) >= 1))
        iPassed = 1;
    if((iPassed == 0) && (iPMlevel + iArcane1  >= 4))
        iPassed = 1;
    if((iPassed == 0) && (iPMlevel + iArcane2  >= 4))
        iPassed = 1;
    if((iPassed == 0) && (iPMlevel + iArcane3  >= 3))
        iPassed = 1;
    if(iPassed == 0)
        return FALSE;

    return TRUE;
}
