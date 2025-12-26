// movement rate functions for use with boots of travel
// (equip and unequip events); these also get called from
// mount/dismount scripts as well as the respawn script

#include "wog_horse_inc"

const string WOG_BOOT_EFFECT = "WOG_BOOT_EFFECTS";

const int DEFAULT_BOOTS_SPEED = 50;
const int DEFAULT_HORSE_SPEED = 60;

int GetBootsOfTravelEquipped(object creature);

// Check if BootsofTraveling are equipped and apply effect if they are,
// unless the PC is mounted.
void ApplyBootEffect(object pc, int equipEvent, float delay=0.0f);

// Check if BootsofTraveling are equipped and remove effect if they are. This
// should be called before actually mounting a horse.
void RemoveBootEffect(object pc, int unequipEvent, float delay=0.0f);

// check if the PC is indoors
int GetIsIndoors(object pc);

// get applicable movement rate increase for boots
int GetBootSpeed(object pc);

// get applicable movement rate increase for horse riding
int GetHorseSpeed(object rider, object horse);

// get the monk speeed bonus (eg 10 for monk 3-5)
int GetMonkSpeed(object pc);

// implementations
void listEffects(object pc, string caller="wog_speed_inc")
{
    effect e = GetFirstEffect(pc);
    while ( GetIsEffectValid(e) )
    {
        int etype = GetEffectType(e);
        DebugMessage("["+caller+"] effect " + IntToString(etype) + " by " + GetName(GetEffectCreator(e)));
        if (etype == EFFECT_TYPE_HASTE)
            PrintString("["+caller+"] effect is haste");
        else if (etype == EFFECT_TYPE_MOVEMENT_SPEED_DECREASE)
            PrintString("["+caller+"] effect is speed decrease");
        else if (etype == EFFECT_TYPE_MOVEMENT_SPEED_INCREASE)
            PrintString("["+caller+"] effect is speed increase");
        e = GetNextEffect(pc);
    }
}

int GetBootsOfTravelEquipped(object pc)
{
    if ( !GetIsObjectValid(pc) )
        return FALSE;
    object boots = GetItemInSlot(INVENTORY_SLOT_BOOTS, pc);
    return ( GetIsObjectValid(boots) && GetTag(boots) == "BootsofTraveling" );
}

void RemoveBootEffect(object pc, int unequipEvent, float delay=0.0f)
{
    if ( !GetIsObjectValid(pc) )
    {
        DebugMessage("[wog_speed_inc] RemoveBootEffect: pc argument is invalid");
        return;
    }

    // check for boots and remove effect: used when mounting a horse
    object boots = GetItemInSlot(INVENTORY_SLOT_BOOTS, pc);
    int doit = GetIsObjectValid(boots) && GetTag(boots) == "BootsofTraveling";
    // always remove effect when unequipping boots
    doit = doit || unequipEvent;
    if (doit)
    {
        object creator = GetEffectCreatorObject(WOG_BOOT_EFFECT);
        effect e = GetFirstEffect(pc);
        while ( GetIsEffectValid(e) )
        {
            int etype = GetEffectType(e);
            DebugMessage("[wog_speed_inc] RemoveBootEffect: effect " + IntToString(etype) + " by " + GetName(GetEffectCreator(e)));
            if(GetEffectCreator(e) == creator)
            {
                DebugMessage("[wog_speed_inc] RemoveBootEffect: removing a speed increase from " + GetName(pc));
                if (delay > 0.0)
                    DelayCommand(delay, AssignCommand(creator, RemoveEffect(pc, e)));
                else
                    AssignCommand(creator, RemoveEffect(pc, e));
            }
            e = GetNextEffect(pc);
        }
    }
}

void ActionApplySpeed(object pc, int speed)
{
    effect e = SupernaturalEffect(EffectMovementSpeedIncrease(speed));
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, e, pc);
}

void ApplyBootEffect(object pc, int equipEvent, float delay=0.0f)
{
    if ( !GetIsObjectValid(pc) )
    {
        DebugMessage("[wog_speed_inc] ApplyBootEffect: pc argument is invalid");
        return;
    }

    if ( HorseGetIsMounted(pc) )
    {
        DebugMessage("[wog_speed_inc] ApplyBootEffect: boots equipped while mounted, not applying speed effect");
        if (equipEvent) SendMessageToPC(pc, "Boots of Traveling do not work while mounted");
        return; // PC equipped boots while mounted: ignore
    }

    if ( GetIsIndoors(pc) )
    {
        DebugMessage("[wog_speed_inc] ApplyBootEffect: boots equipped while indoors, not applying speed effect");
        if (equipEvent) SendMessageToPC(pc, "Boots of Traveling only work outdoors");
        return; // PC equipped boots while indoors: ignore
    }

    // check for boots and add effect: used when unmounting a horse
    object boots = GetItemInSlot(INVENTORY_SLOT_BOOTS, pc);
    int doit = GetIsObjectValid(boots) && GetTag(boots) == "BootsofTraveling";

    // always apply effect when equipping boots
    doit = doit || equipEvent;

    // check if effect is already in place
    object creator = GetEffectCreatorObject(WOG_BOOT_EFFECT);
    effect e = GetFirstEffect(pc);
    while ( GetIsEffectValid(e) )
    {
        int etype = GetEffectType(e);
        DebugMessage("[wog_speed_inc] ApplyBootEffect: effect " + IntToString(etype) + " by " + GetName(GetEffectCreator(e)));
        if(GetEffectCreator(e) == creator)
        {
            DebugMessage("[wog_speed_inc] ApplyBootEffect: found existing WOG_BOOT_EFFECT on " + GetName(pc));
            doit = FALSE;
            break;
        }
        e = GetNextEffect(pc);
    }

    if (doit)
    {
        int speed = GetBootSpeed(pc);
        DebugMessage("[wog_speed_inc] ApplyBootEffect: "
            + GetName(pc) + " gets +" + IntToString(speed)
            + " by " + GetName(creator));
        if (delay > 0.0)
            DelayCommand(delay, AssignCommand(creator, ActionApplySpeed(pc, speed)));
        else
            AssignCommand(creator, ActionApplySpeed(pc, speed));
    }
}

// check if the PC is indoors
int GetIsIndoors(object pc)
{
    if ( !GetIsObjectValid(pc) )
        return FALSE;

    object area = GetArea(pc);
    if ( !GetIsObjectValid(area) )
    {
        DebugMessage("[wog_speed_inc] GetIsIndoors: area is invalid");
        return FALSE;
    }
    return GetIsAreaInterior(area);
}

int GetMonkSpeed(object pc)
{
    // monk speed should not stack
    int monkSpeed = 0;
    int nMonk=GetLevelByClass(CLASS_TYPE_MONK, pc);
    while (nMonk>2)
    {
        monkSpeed += 10;
        nMonk -= 3;
    }
    return monkSpeed;
}

int GetBootSpeed(object pc)
{
    int ret = DEFAULT_BOOTS_SPEED;

    int monkSpeed = GetMonkSpeed(pc);
    //if (monkSpeed > 0)
    //{
    //    int fixedMBS = GetLocalInt(GetModule(), "FIXMBS");
    //    if (fixedMBS > 0)
    //    {
    //        PrintString("[wog_speed_inc] fixed MBS: " + IntToString(fixedMBS));
    //        return fixedMBS;
    //    }
    //}

    int barbSpeed = 0;
    int nBarb=GetLevelByClass(CLASS_TYPE_BARBARIAN, pc);
    if (nBarb > 0) // has barbarian +10% bonus, should stack but doesn't
        barbSpeed = 10;
    PrintString("[wog_speed_inc] barb speed: " + IntToString(barbSpeed));
    PrintString("[wog_speed_inc] monk speed: " + IntToString(monkSpeed));
    PrintString("[wog_speed_inc] base speed: " + IntToString(ret));

    // speed increase does not add correctly with monks
    switch (monkSpeed)
    {
        case 0:
            break;
        case 10:
        case 20:
        case 30:
            ret -= monkSpeed;
            break;
        case 40:
            ret = 15;
            break;
        case 50:
            ret = 10;
            break;
        case 60:
            ret = 10;
            break;
        default:
            ret = 5;
    }
    if (ret < 0)
        ret = 0;
    ret += barbSpeed;

    DebugMessage("[wog_speed_inc] final boot speed: " + IntToString(ret));
    return ret;
}

int GetHorseSpeed(object rider, object horse)
{
    int ret = DEFAULT_HORSE_SPEED;
    int monkSpeed = GetMonkSpeed(rider);

    //int fixedHS = GetLocalInt(GetModule(), "FIXHS");
    //if (fixedHS > 0)
    //{
    //    PrintString("[wog_speed_inc] fixed horse speed: " + IntToString(fixedHS));
    //    return fixedHS;
    //}

    // barbarians get +10%: we will let that stack, doesn't actually seem to
    // work -- they are same speed mounted as non-barbs

    // PDK will get bonus at 1st and 5th
    int pdkSpeed = 0;
    int nKnight=GetLevelByClass(CLASS_TYPE_PURPLE_DRAGON_KNIGHT, rider);
    if (nKnight>0)
    {
        pdkSpeed = 70 - DEFAULT_HORSE_SPEED;
        if (nKnight > 4)
            pdkSpeed = 80 - DEFAULT_HORSE_SPEED;
    }

    int barbSpeed = 0;
    int nBarb=GetLevelByClass(CLASS_TYPE_BARBARIAN, rider);
    if (nBarb > 0) // has barbarian +10% bonus, should stack but doesn't
        barbSpeed = 10;

    DebugMessage("[wog_speed_inc] monk speed: " + IntToString(monkSpeed));
    DebugMessage("[wog_speed_inc] barb speed: " + IntToString(barbSpeed));
    DebugMessage("[wog_speed_inc] pdk speed: " + IntToString(pdkSpeed));
    DebugMessage("[wog_speed_inc] base speed: " + IntToString(ret));

    if (pdkSpeed > 0)
        ret += pdkSpeed;
    else
        ret += barbSpeed;

    // speed increase does not add correctly with monks
    switch (monkSpeed)
    {
        case 0:
            break;
        case 10:
            ret = 27;
            break;
        case 20:
            ret = 10;
            break;
        default: // adding any increase at all makes a monk faster than a horse
            ret = 0;
    }

    DebugMessage("[wog_speed_inc] final horse speed: " + IntToString(ret));
    return ret;
}


