// override summon script for paladin's warhorse.
// this script does the same thing as x3_s3_palmount
// except it does some custom setup after getting the mount

#include "wog_horse_inc"

string GetPalWarHorse(object pally)
{
    string ret = HORSE_PALADIN_PREFIX;
    int nLevel = GetLevelByClass(CLASS_TYPE_PALADIN,pally);
    int nMountNum=1;
    if (nLevel > 7 && nLevel < 11) nMountNum=2;
    else if (nLevel > 10 && nLevel < 15) nMountNum=3;
    else if (nLevel > 14 && nLevel < 25) nMountNum=4;
    else if (nLevel > 24 && nLevel < 30) nMountNum=5;
    else if (nLevel > 29 && nLevel < 35) nMountNum=6;
    else if (nLevel > 34 && nLevel < 40) nMountNum=7;
    else if (nLevel > 39) nMountNum=8;
    return ret + IntToString(nMountNum);
}

void doCreateHorse(object pc)
{
    object whistle = InitWhistle(pc);
    if ( !CheckHorseAllowed(pc, GetArea(pc)) )
    {
        SendMessageToPC(pc, "Horses are not allowed here; please go outside to summon your mount.");
        return;
    }
    string name = GetLocalString(whistle, "SAVED_SUMMHORSE_NAME");
    object horse = CreateHorse(pc, GetPalWarHorse(pc));

    // default appearance: one without saddlebags :-)
    //if (app == 0)
    SetCreatureAppearanceType(horse, 514);
    if (name != "")
        SetName(horse, name);

    SetLocalObject(horse, "MY_MASTER", pc);
    SetLocalObject(pc, "MY_SUMMONED_HORSE", horse);

    // work-around for auto-started monitor
    int nCurrentTime = HORSE_SupportAbsoluteMinute();
    int nDespawnTime = nCurrentTime+(60*24*2); // 48 hours
    SetLocalInt(pc, "nX3_PALADIN_UNSUMMON", nDespawnTime);
    AssignCommand(GetModule(), DelayCommand(DEFAULT_HORSE_UNSUMMON, DelayedUnsummon(horse)));
}


void main()
{
    object pally = OBJECT_SELF;
    if ( !GetLocalInt(GetModule(), "HORSE_ENABLED") )
    {
        SendMessageToPC(pally, "Horses are currently disabled");
        return;
    }

    //int bPHBDuration=GetLocalInt(GetModule(),"X3_HORSE_PALADIN_USE_PHB");
    //object oMount=HorseSummonPaladinMount();

    location loc = HORSE_SupportGetMountLocation(pally, pally);
    effect summon = EffectVisualEffect(VFX_FNF_SUMMON_MONSTER_2);
    DelayCommand(0.5, ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, summon, loc, 6.0));
    DelayCommand(2.5, doCreateHorse(pally));
}
