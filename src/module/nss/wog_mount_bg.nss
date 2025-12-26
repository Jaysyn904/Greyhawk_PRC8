// summon blackguard mount: nightmare

#include "x3_inc_horse"
#include "x2_inc_switches"
#include "wog_horse_inc"

void doCreateHorse(object pc)
{
    object whistle = InitWhistle(pc);
    string name = GetLocalString(whistle, "SAVED_SUMMHORSE_NAME");
    //int app = GetLocalInt(whistle, "SAVED_SUMMHORSE_APP");
    //object horse = CreateHorse(pc, HORSE_BLACKGUARD, app);
    object horse = CreateHorse(pc, HORSE_BLACKGUARD);
    if (name != "")
        SetName(horse, name);
    SetLocalObject(horse, "MY_MASTER", pc);
    SetLocalObject(pc, "MY_SUMMONED_HORSE", horse);
    AssignCommand(GetModule(), DelayCommand(DEFAULT_HORSE_UNSUMMON, DelayedUnsummon(horse)));
}

void doit();

void handleActivate()
{
    object pc = GetItemActivator();
    if ( !CheckHorseAllowed(pc, GetArea(pc)) )
    {
        SendMessageToPC(pc, "Horses are not allowed here; please go outside to summon your mount.");
        return;
    }
    AssignCommand(pc, doit());
}
void handleAcquire()
{
    object pc = GetModuleItemAcquiredBy();
    object book = GetModuleItemAcquired();
    string tag = GetTag(book);
    DebugMessage("[wog_mount_bg] handleAcquire by: " + GetName(pc));
    DebugMessage("[wog_mount_bg] handleAcquire of: " + GetName(book) + " " + tag);

    // look for one that is not the one being acquired
    int found = FALSE;
    object cur = GetFirstItemInInventory(pc);
    while ( GetIsObjectValid(cur) )
    {
        if ( GetTag(cur) == tag && cur != book) // found another one
        {
            found = TRUE;
            cur = OBJECT_INVALID; // break out
        }
        else
            cur = GetNextItemInInventory(pc);
    }
    if (found)
    {
        SendMessageToPC(pc, "You can only have one " + GetName(book));
        DestroyObject(book);
    }
}

void main()
{
    switch ( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_ACTIVATE:
            handleActivate();
            break;
        case X2_ITEM_EVENT_ACQUIRE:
            handleAcquire();
            break;
    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}

void doit()
{
    object bg = OBJECT_SELF;
    if ( !GetLocalInt(GetModule(), "HORSE_ENABLED") )
    {
        SendMessageToPC(bg, "Horses are currently disabled");
        return;
    }
    int dmg = d4(3);

    // check and take component
    float visDuration = 6.0f;
    object comp = GetItemPossessedBy(bg, "NW_IT_MSMLMISC19"); // pixie dust
    int hasComp = GetIsObjectValid(comp);
    if ( hasComp)
        visDuration += 1.0f;

    int bgLevel = GetLevelByClass(CLASS_TYPE_BLACKGUARD, bg);
    DebugMessage("[wog_mount_bg] BG level: " + IntToString(bgLevel));
    if (bgLevel == 0) // used via UMD
    {
        dmg = d6(6);
    }
    if (bgLevel >= 5)
        visDuration += 1.0f;

    //PrintString("[wog_mount_bg] visDuration: " + FloatToString(visDuration));

    effect edmg = EffectDamage(dmg, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_PLUS_TWENTY);
    effect summon = EffectVisualEffect(VFX_FNF_SUMMON_GATE);

    location loc = HORSE_SupportGetMountLocation(bg, bg);
    DelayCommand(0.5f,
        ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, summon, loc, visDuration));
    DelayCommand(3.0f,
        ApplyEffectToObject(DURATION_TYPE_INSTANT, edmg, bg));

    if (bgLevel == 0)
    {
        DelayCommand(4.0f,
            FloatingTextStringOnCreature("I really should not mess with books like this!", bg, FALSE));
        return;
    }
    if (bgLevel < 5)
    {
        DelayCommand(4.0f,
            FloatingTextStringOnCreature("You fail to summon anything: blackguard level is too low.", bg, FALSE));
        return;
    }
    if ( !GetIsObjectValid(comp) )
    {
        DelayCommand(4.0f,
            FloatingTextStringOnCreature("Damn it! I am missing a material component!", bg, FALSE));
        return;
    }
    // OK: we are ready for action
    DebugMessage("[wog_mount_bg] summoning a fell steed");
    DelayCommand(5.0f, DestroyObject(comp));
    DelayCommand(5.5f, doCreateHorse(bg));
}

