// start the demon battle
#include "nw_i0_plot"
const string ENCOUNTER_S = "web_enc_south";
const string ENCOUNTER_W = "web_enc_west";
const string ENCOUNTER_E = "web_enc_east";
const string WP_BATTLE_S = "web_battle_south";
const string WP_BATTLE_W = "web_battle_west";
const string WP_BATTLE_E = "web_battle_east";

const string SPAWN_TAG = "web_wavespawn";
const float SLEEP = 30.0;
const string CORPSE_RESREF = "web_rogandeath";
const string ROGAN_RESREF = "web_centaur";

const int NUM_WAVES = 3;

string getNextCreature(int wave, int final);
void ActionPreBattleSequence(object rogan, object pc);
void ActionSpawnWave(float partyCR, int wave);
void ActionBattleSequence(float partyCR, int wave);
void ActionPostBattleSequence();
void ActionDoSpawns(float targetCR, int wave, string start, string dest, int final=FALSE);

void main()
{
    PrintString("[rogan_b0] OBJECT_SELF = " + GetName(OBJECT_SELF));
    //object actionObject = GetArea(OBJECT_SELF);
    object actionObject = GetObjectByTag("web_centaurBattle");
    object rogan = GetObjectByTag("web_centaur");
    object pc = GetPCSpeaker();
    PrintString("[rogan_b0] calling ActionPreBattleSequence: rogan=" + GetName(rogan) + " pc=" + GetName(pc));
    AssignCommand(actionObject, ActionPreBattleSequence(rogan, pc));
}

// runs once, then fires ActionSpawnWave
void ActionPreBattleSequence(object rogan, object pc)
{
    PrintString("[rogan_b0] ActionPreBattleSequence "+GetTag(OBJECT_SELF)+" START = " + GetName(OBJECT_SELF));
    SetLocalInt(GetArea(rogan), "CUSTOM_SPAWNS", TRUE); // block the area cleanup script
    SetLocalObject(OBJECT_SELF, "ROGAN", rogan);
    SetLocalInt(rogan, "INBATTLE", TRUE); // block his conversation

    // clear state from previous battle
    DeleteLocalInt(rogan, "ROGAN_DIED");
    DeleteLocalInt(rogan, "ROGAN_LIVED");

    // determine party CR
    float frac = 0.70; // .70, 0.35, 0.175, 0.09, etc
    float partyCR = 0.0;
    object pm = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(pm) )
    {
        float cr = IntToFloat(GetHitDice(pm));
        PrintString("[rogan_b0] ActionPreBattleSequence: " + GetName(pm) + " has CR=" + FloatToString(cr));
        partyCR += frac * cr;
        frac = 0.5 * frac;
        DelayCommand(3.0, DayToNight(pm, 3.0f));
        pm = GetNextFactionMember(pc, TRUE);
    }
    PrintString("[rogan_b0] ActionPreBattleSequence: party CR = " + FloatToString(partyCR));

    // meditate for 6 seconds
    DelayCommand(0.1, AssignCommand(rogan, ClearAllActions()));
    DelayCommand(0.2,
        AssignCommand(rogan, ActionPlayAnimation(ANIMATION_LOOPING_MEDITATE, 1.0, 6.0)));

    // announce
    DelayCommand(8.0,
        AssignCommand(rogan, ActionSpeakString("Listen! Here they come!")));

    // start spawns
    DelayCommand(10.0, ActionSpawnWave(partyCR, 1));
    PrintString("[rogan_b0] ActionPreBattleSequence - DONE");
}

// monitors battle wave until it is over (rogan is dead, all enemies dead), then
// fires either (i) a new ActionSpawnWave or (ii) ActionPostBattleSequence
void ActionBattleSequence(float partyCR, int wave)
{
    PrintString("[rogan_b0] ActionBattleSequence "+GetTag(OBJECT_SELF)+" START - "
        + " wave=" + IntToString(wave) + " cr=" + FloatToString(partyCR));
    object rogan = GetLocalObject(OBJECT_SELF, "ROGAN");
    //object rogan = GetNearestObjectByTag("web_centaur");
    if ( !GetIsObjectValid(rogan) )
    {
        // TODO: BUG handling
        PrintString("[rogan_b0] ActionBattleSequence: rogan is not valid object, terminating");
        return;
    }
    // check rogan or his corpse for state (see rogan_ondeath)
    PrintString("[rogan_b0] ActionBattleSequence: checking rogan...");
    int roganIsAlive = TRUE;
    if (GetLocalInt(rogan, "ROGAN_DIED"))
    {
        //DelayCommand(12.0, ActionPostBattleSequence());
        PrintString("[rogan_b0] ActionBattleSequence: rogan died, no more waves");
        wave = NUM_WAVES; // make this the last wave
        roganIsAlive = FALSE;
    }

    PrintString("[rogan_b0] ActionBattleSequence: checking for enemies...");
    int n = 0;
    //object critter = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, OBJECT_SELF, n);
    object critter = GetObjectByTag(SPAWN_TAG, n);
    int enemies = FALSE;
    while (GetIsObjectValid(critter) && !enemies)
    {
        if ( !GetIsDead(critter) )
        {
            PrintString("[rogan_b0] ActionBattleSequence: found enemy " + GetName(critter));
            enemies = TRUE;
        }
        n++;
        //critter = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, OBJECT_SELF, n);
        critter = GetObjectByTag(SPAWN_TAG, n);
    }

    PrintString("[rogan_b0] ActionBattleSequence: checking for PCs...");
    object pc = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, OBJECT_SELF);
    int friends = GetIsObjectValid(pc);

    PrintString("[rogan_b0] ActionBattleSequence: enemies=" + IntToString(enemies)
        + " friends=" + IntToString(friends)
        + " roganIsAlive=" + IntToString(roganIsAlive));
    if (enemies && (friends || roganIsAlive))
    {
        PrintString("[rogan_b0] ActionBattleSequence: going back to sleep");
        DelayCommand(SLEEP, ActionBattleSequence(partyCR, wave)); // same wave
        return;
    }
    PrintString("[rogan_b0] ActionBattleSequence: battle is over");

    if (wave < NUM_WAVES)
    {
        // up the CR a bit?
        partyCR = partyCR * 1.2;
        wave++;
        object wp = GetObjectByTag("SPAWN_Rogan");
        DelayCommand(2.0,
            AssignCommand(rogan, ActionSpeakString("This is but a short respite before the next wave")));
        DelayCommand(2.2,
            ActionForceMoveToObject(wp, FALSE, 1.0f, 9.0f));
        PrintString("[rogan_b0] ActionBattleSequence: end of wave, next wave CR = " + FloatToString(partyCR));
        DelayCommand(18.0, ActionSpawnWave(partyCR, wave));
        return;
    }

    PrintString("[rogan_b0] ActionBattleSequence - DONE - end of final wave");
    DelayCommand(5.0, ActionPostBattleSequence());
}

// creates all the demons for one wave of the battle, then fires
// ActionBattleSequence to monitor the fight
void ActionSpawnWave(float partyCR, int wave)
{
    // spawn this wave
    PrintString("[rogan_b0] ActionSpawnWave "+GetTag(OBJECT_SELF)+" START: spawning creatures for wave "
        + IntToString(wave) + " and partyCR " + FloatToString(partyCR));
    switch(wave)
    {
        case 1:
            DelayCommand(1.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_S, WP_BATTLE_S));
            DelayCommand(10.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_E, WP_BATTLE_E));
            DelayCommand(20.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_W, WP_BATTLE_W, TRUE));
            break;
        case 2:
            DelayCommand(1.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_S, WP_BATTLE_S));
            DelayCommand(20.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_E, WP_BATTLE_E));
            DelayCommand(20.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_W, WP_BATTLE_W, TRUE));
            break;
        case 3:
            DelayCommand(1.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_W, WP_BATTLE_W));
            DelayCommand(2.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_E, WP_BATTLE_E));
            DelayCommand(20.0, ActionDoSpawns(partyCR, wave, ENCOUNTER_S, WP_BATTLE_S, TRUE));
            break;
    }
    DelayCommand(24.0, ActionBattleSequence(partyCR, wave));
    PrintString("[rogan_b0] ActionSpawnWave - DONE");
}

void ActionPostBattleSequence()
{
    PrintString("[rogan_b0] ActionPostBattleSequence "+GetTag(OBJECT_SELF)+" START");
    object rogan = GetLocalObject(OBJECT_SELF, "ROGAN");
    //object rogan = GetNearestObjectByTag("web_centaur");
    DeleteLocalObject(OBJECT_SELF, "ROGAN");
    if ( !GetIsObjectValid(rogan) )
    {
        PrintString("[rogan_b0] ActionPostBattleSequence: failed to find rogan");
        return;
    }
    if (GetLocalInt(rogan, "ROGAN_DIED"))
    {
        PrintString("[rogan_b0] ActionPostBattleSequence: rogan is dead, respawning");
        location loc = GetLocation(rogan);
        // ressurect rogan by respawning
        effect e = EffectVisualEffect(VFX_IMP_RAISE_DEAD);
        ApplyEffectAtLocation(DURATION_TYPE_INSTANT, e, loc);
        object tmp = CreateObject(OBJECT_TYPE_CREATURE, ROGAN_RESREF, loc);
        // destroy the corpse
        SetPlotFlag(rogan, FALSE);
        DestroyObject(rogan);
        rogan = tmp;
        SetLocalInt(rogan, "ROGAN_DIED", TRUE);
    }
    else
    {
        SetLocalInt(rogan, "ROGAN_LIVED", TRUE);
    }

    // check for and remove left-over enemies
    int n = 0;
    object critter = GetObjectByTag(SPAWN_TAG, n);
    int enemies = FALSE;
    while (GetIsObjectValid(critter) )
    {
        if ( !GetIsDead(critter) )
        {
            PrintString("[rogan_b0] ActionPostBattleSequence: destroying: " + GetName(critter));
            DestroyObject(critter);
        }
        n++;
        critter = GetObjectByTag(SPAWN_TAG, n);
    }

    object pc = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, rogan);
    object pm = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(pm) )
    {
        DelayCommand(2.0, NightToDay(pm, 4.0f));
        pm = GetNextFactionMember(pc, TRUE);
    }

    // announce
    object wp = GetObjectByTag("SPAWN_Rogan");
    DelayCommand(2.0, AssignCommand(rogan, ActionSpeakString("Wow! I'm glad that is over.")));
    DelayCommand(2.2, ActionForceMoveToObject(wp, FALSE, 1.0f, 9.0f));

    DeleteLocalInt(rogan, "INBATTLE"); // unblock Rogan's conversation
    DeleteLocalInt(GetArea(rogan), "CUSTOM_SPAWNS"); // unblock the area cleanup script
    PrintString("[rogan_b0] ActionPostBattleSequence - DONE");
}

void ActionDoSpawns(float targetCR, int wave, string start, string dest, int final=FALSE)
{
    object wp = GetObjectByTag(dest);
    if (!GetIsObjectValid(wp))
    {
        PrintString("[rogan_b0] SpawnWave: failed to find WP " + dest);
        return;
    }
    location loc = GetLocation(wp);
    float cr = 0.0;
    int num = 0;
    int numFailures = 0;
    while (cr < targetCR)
    {
        string resref = getNextCreature(wave, final);
        object critter = CreateObject(OBJECT_TYPE_CREATURE, resref, loc, TRUE, SPAWN_TAG);
        if (!GetIsObjectValid(critter))
        {
            PrintString("[rogan_b0] SpawnWave: failed to create " + resref);
            numFailures++;
        }
        else
        {
            cr += GetChallengeRating(critter);
            //AssignCommand(critter, ActionMoveToObject(wp, TRUE));
        }
        num++;
        if (num>20 || numFailures > 3)
        {
            PrintString("[rogan_b0] SpawnWave: reached limit: "
                + IntToString(num) + "," + IntToString(numFailures));
            return;
        }
    }
    PrintString("[rogan_b0] ActionDoSpawns: " + IntToString(num) + " creatures spawned");
}

string getNextCreature(int wave, int final)
{
    int n = Random(32); // 0-31
    switch(wave)
    {
        case 0:
            n = Random(21); // 0-20
            if (final) n = 10 + Random(19); // 10-28
        case 1:
            n = 5 + Random(25); // 5-29
            if (final) n = 20 + Random(11); // 21-30
        case 2:
            n = 10 + Random(21); // 10-30
            if (final) n = 28 + Random(4); // 28-31
    }
    switch(n)
    {
        case 0: return "nw_dmsucubus";
        case 1: return "zep_osyluth2";
        case 2: return "nw_doomkght";
        case 3: return "zep_spidfiend1";
        case 4: return "zep_spidfiend2";
        case 5: return "zep_spidfiend3";
        case 6: return "zep_spidfiend4";
        case 7: return "zep_spidfiend5";
        case 8: return "nw_dmvrock";
        case 9: return "zep_bebilithc";
        case 10: return "zep_cornugon";
        case 11: return "zep_cornugona";
        case 12: return "zep_flerinyes1";
        case 13: return "x2_spiderdemo001";
        case 14: return "zep_hamatula_35e";
        case 15: return "zep_oschore";
        case 16: return "zep_demonvorlan";
        case 17: return "zep_bebilithb";
        case 18: return "zep_gelugon";
        case 19: return "zep_glabrezu";
        case 20: return "zep_goristro";
        case 21: return "zep_cornugongr";
        case 22: return "zep_balor_001";
        case 23: return "zep_balor_002";
        case 24: return "zep_balor_003";
        case 25: return "zep_balor_006";
        case 26: return "nw_devil001";
        case 27: return "x2_pitfiend001";
        case 28: return "nw_balorboss";
        case 29: return "zep_pitfiend";
        case 30: return "zep_marilith";
        case 31: return "zep_marilithbg";
    }
    // just in case we have a bug:
    return "nw_dmsucubus";
}
