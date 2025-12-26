//::///////////////////////////////////////////////
//:: FileName sumlvl8cond
//:://////////////////////////////////////////////

int StartingConditional()
{

    // Restrict based on the player's class
    int iPassed = 0;
    int iPMlevel = ((GetLevelByClass(CLASS_TYPE_PALE_MASTER, GetPCSpeaker()))/2);
    int iArcane2 = (GetLevelByClass(CLASS_TYPE_SORCERER, GetPCSpeaker()));
    int iArcane3 = (GetLevelByClass(CLASS_TYPE_WIZARD, GetPCSpeaker()));

    if(GetLevelByClass(CLASS_TYPE_CLERIC, GetPCSpeaker()) >= 15)
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_DRUID, GetPCSpeaker()) >= 13))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_WIZARD, GetPCSpeaker()) >= 15))
        iPassed = 1;
    if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_SORCERER, GetPCSpeaker()) >= 16))
        iPassed = 1;
    if((iPassed == 0) && (GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, GetPCSpeaker())) && (GetLevelByClass(CLASS_TYPE_CLERIC, GetPCSpeaker()) >= 13))
        iPassed = 1;
    if((iPassed == 0) && (iPMlevel + iArcane2  >= 16))
        iPassed = 1;
    if((iPassed == 0) && (iPMlevel + iArcane3  >= 15))
        iPassed = 1;
    if(iPassed == 0)
        return FALSE;

    return TRUE;
}
