
#include "_mod_include"
// globe was smashed

void spawn1(location loc, object wp, int offset);
void spawn2(location loc, object wp, int offset);
void spawn3(location loc, object wp, int offset);
void spawn4(location loc, object wp, int offset);
void spawn5(location loc, object wp, int offset);
void spawn6(location loc, object wp, int offset);
void pickSpawn(location loc, object wp, int offset);

// refrefs of creatures that can be spawned
const string ELEM_AIR_GREATER = "nw_airgreat";
const string ELEM_AIR_HUGE = "nw_airhuge";
const string ELEM_AIR_ELDER = "nw_airelder";

const string SHADOW_GREATER = "wpm_gtr_shadow";
const string SHADOW_EPIC = "wpm_epic_shadow";

const string WILL_O_WISP = "wpm_willowisp";
const string EFREETI_LORD = "wpm_efreeti_lord";

void main()
{
    object globe = OBJECT_SELF;

    // compute offset to scale spawns
    object smasher = GetLastKiller();
    int offset = 0;
    int lvl = GetLevelByPosition(1, smasher)
        + GetLevelByPosition(2, smasher)
        + GetLevelByPosition(3, smasher);
    if (lvl > 24)
        offset = 2;
    else if (lvl > 20)
        offset = 1;


    int hasKey = GetLocalInt(globe, "HasKey");
    location loc = GetLocation(globe);
    object wp = GetNearestObjectByTag("SPAWN_globe");
    if ( hasKey )
    {
        if (dbg) PrintString("[wpm_globe_smash] HasKey = TRUE");
        object key = CreateObject(OBJECT_TYPE_ITEM, "WPM_GlobeKey", loc);
        if (GetIsObjectValid(key) )
            if (dbg) PrintString("[wpm_globe_smash] created WPM_GlobeKey OK");
        else
            if (dbg) PrintString("[wpm_globe_smash] created WPM_GlobeKey FAILED");
    }
    else
        if (dbg) PrintString("[wpm_globe_smash] HasKey = FALSE");

    pickSpawn(loc, wp, offset);
}

void pickSpawn(location loc, object wp, int offset)
{
    // allow wpm_p1a_init to preset these values
    int sv = GetLocalInt(wp, "SPAWN_VALUE");
    if (sv == 0)
        sv = d4(); // if not set, random choice
    switch(sv)
    {
        case 1:
            spawn1(loc, wp, offset);
            break;
        case 2:
            spawn2(loc, wp, offset);
            break;
        case 3:
            spawn3(loc, wp, offset);
            break;
        case 4:
            spawn4(loc, wp, offset);
            break;
        case 5:
            spawn5(loc,wp, offset);
            break;
        case 6:
            spawn6(loc, wp, offset);
            break;
    }

}

// spawn air elementals
void spawn1(location loc, object wp, int offset)
{
    int i = d6() + offset;
    if (i < 4)
    {
        // spawn 4-12 greater air elem
        int n = d3(4);
        for (i=0; i<n; i++)
        {
            object elem = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(ELEM_AIR_GREATER), loc);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, elem);
            AssignCommand(elem, ActionAttack(nearestPC));
        }
    }
    else if (i < 6)
    {
        // spawn 2-8 huge air elem
        int n = d4(2);
        for (i=0; i<n; i++)
        {
            object elem = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(ELEM_AIR_HUGE), loc);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, elem);
            AssignCommand(elem, ActionAttack(nearestPC));
        }
    }
    else
    {
        // spawn 2-5 elder air elem
        int n = d4() + 1;
        for (i=0; i<n; i++)
        {
            object elem = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(ELEM_AIR_ELDER), loc);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, elem);
            AssignCommand(elem, ActionAttack(nearestPC));
        }
    }
}

// spawn shadows
void spawn2(location loc, object wp, int offset)
{
    int i = d6() + offset;
    if (i < 4)
    {
        // spawn 2-8 greater shadows
        int n = d4(2) + offset;
        for (i=0; i<n; i++)
        {
            object shadow = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(SHADOW_GREATER), loc);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, shadow);
            AssignCommand(shadow, ActionAttack(nearestPC));
        }
    }
    else // 5-6
    {
        // spawn 2-4 epic shadows
        int n = d2(2) + offset;
        for (i=0; i<n; i++)
        {
            object shadow = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(SHADOW_EPIC), loc);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, shadow);
            AssignCommand(shadow, ActionAttack(nearestPC));
        }
    }
}

// willowisps
void spawn3(location loc, object wp, int offset)
{
    // spawn 8d6 of more custom willowisps
    int n = d6(8+offset);
    int i;
    for (i=0; i<n; i++)
    {
        object wisp = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(WILL_O_WISP), loc);
        // pick nearest PC and attack
        object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, wisp);
        AssignCommand(wisp, ActionAttack(nearestPC));
    }
}


// efreeti lord
void spawn4(location loc, object wp, int offset)
{
    int n = 1 + offset;
    int i;
    for (i=0; i<n; i++)
    {
        object efreet = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(EFREETI_LORD), loc);
        // pick nearest PC and attack
        object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, efreet);
        AssignCommand(efreet, ActionAttack(nearestPC));
    }
}

// psuedo-mord's disjunction
void spawn5(location loc, object wp, int offset)
{
    effect visual = EffectVisualEffect(VFX_FNF_DISPEL_DISJUNCTION);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, visual, loc);
    int i = 1;
    object target = GetNearestObject(OBJECT_TYPE_CREATURE, wp, i);
    int cLevel = 32 + 4*offset;
    while ( GetIsObjectValid(target) )
    {
        if ( GetDistanceBetween(wp, target) <= 10.0 ) // 10m==30ft radius
        {
            // dispel one effect and lower SR (10)
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDispelMagicBest(cLevel), target);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectSpellResistanceDecrease(10), target, RoundsToSeconds(40));
        }
        i++;
        target = GetNearestObject(OBJECT_TYPE_CREATURE, wp, i);
    }
}

// random loot: 2-5 potions
void spawn6(location loc, object wp, int offset)
{
    string base = "nw_it_mpotion";
    int n = d4() + 1;
    int i;
    for (i=0; i<n; i++)
    {
        int p = d20();
        string rr;
        if (p < 10)
            rr = base + "00" + IntToString(p);
        else
            rr = base + "0" + IntToString(p);
        object pot = CreateObject(OBJECT_TYPE_ITEM, GetStringLowerCase(rr), loc);
    }
}

