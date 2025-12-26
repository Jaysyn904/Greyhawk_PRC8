
#include "prc_inc_spells"

void ActionMonitor(object o);

void ActionDestruct();

void main()
{
    ExecuteScript("nw_c2_default7", OBJECT_SELF);
    object lolth = OBJECT_SELF;
    object wp = GetObjectByTag("SPAWN_lolth");

    object src = CreateObject(OBJECT_TYPE_PLACEABLE, "x3_plc_mist",
        GetLocation(wp), TRUE, "web_coremist");
    SetName(src, "The collapsing Demonweb Pits");
    AssignCommand(src, DelayCommand(12.0, ActionMonitor(src)));
}

void Earthquake(location loc, int damageDice=20);
void MeteorSwarm(location loc, int damageDice=20);
void Implosion(location loc);
void CreatePortal(location loc, effect vis);
void DestroyPortal();
void DestructLoop(location loc);

// monitor battle until no monsters left
void ActionMonitor(object src)
{
    PrintString("[web_lolth_death] ActionMonitor - START");
    int enemies = FALSE;
    int n = 1;
    object critter = GetNearestObjectByTag("web_balrog", src, n);
    while (GetIsObjectValid(critter) && !enemies)
    {
        if ( !GetIsDead(critter) )
        {
            PrintString("[web_lolth_death] ActionMonitor: found enemy " + GetName(critter));
            enemies = TRUE;
        }
        n++;
        critter = GetNearestObjectByTag("web_balrog", src, n);
    }
    if (enemies)
    {
        Earthquake(GetLocation(src));
        DelayCommand(12.0, ActionMonitor(src));
    }
    else
        DelayCommand(12.0, ActionDestruct());
    PrintString("[web_lolth_death] ActionMonitor - DONE ");
}

// gradual collapse and destruction of the demonweb
void ActionDestruct()
{
    PrintString("[web_lolth_death] ActionDestruct - START");
    float dt = 6.0; // plus 12 from ActionMonitor = 18

    location loc = GetLocation(GetObjectByTag("SPAWN_lolth"));
    // earthquake
    DelayCommand(dt, Earthquake(loc, 6));

    // earthquake and meteor swarm
    dt += 15.0;
    DelayCommand(dt, Earthquake(loc, 9));
    dt += 1.0;
    DelayCommand(dt, MeteorSwarm(loc, 9));

    // earthquake and meteor swarm and start opening portal, currently unsafe :-)
    dt += 12.0;
    DelayCommand(dt, Earthquake(loc, 12));
    dt += 1.0;
    DelayCommand(dt, MeteorSwarm(loc, 12));
    dt += 1.0;
    DelayCommand(dt, Implosion(loc));

    // earthquake and meteor swarm and start opening portal, currently unsafe :-)
    dt += 9.0;
    DelayCommand(dt, Earthquake(loc, 15));
    dt += 0.1;
    DelayCommand(dt, MeteorSwarm(loc, 15));
    dt += 0.2;
    DelayCommand(dt, Implosion(loc));

    // earthquake and meteor swarm, open portal
    dt += 6.0;
    DelayCommand(dt, Earthquake(loc, 18));
    dt += 0.2;
    DelayCommand(dt, MeteorSwarm(loc, 18));

    dt += 0.4;
    effect openVis = EffectVisualEffect(VFX_FNF_IMPLOSION);
    DelayCommand(dt, CreatePortal(loc, openVis));

    dt += 12.0;
    DelayCommand(dt, DestructLoop(loc));
    PrintString("[web_lolth_death] ActionDestruct - DONE");
}

void CreatePortal(location loc, effect vis)
{
    // TODO: put tag from temple of Farly portal here
    object dest = GetObjectByTag("WP_FharlanghnPortal");
    PrintString("[web_lolth_death] CreatePortal - START");
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, vis, loc);
    object portal = CreateObject(OBJECT_TYPE_PLACEABLE, "web_escape", loc);
    if ( GetIsObjectValid(portal) )
    {
        PrintString("[web_lolth_death] CreatePortal - OK - DONE");
        SetLocalObject(portal, "dest", dest);
    }
    else
        PrintString("[web_lolth_death] CreatePortal - FAILED - DONE");
}

// unused - see web_core_init
void DestroyPortal()
{
    object portal = GetObjectByTag("web_escape");
    object mist = GetObjectByTag("web_coremist");
    if ( GetIsObjectValid(portal) )
    {
        SetPlotFlag(portal, FALSE);
        DestroyObject(portal);
    }
    if ( GetIsObjectValid(mist) )
    {
        SetPlotFlag(portal, FALSE);
        DestroyObject(mist);
    }
}

// keep hammering the area until no PCs left
void DestructLoop(location loc)
{
    PrintString("[web_lolth_death] DestructLoop - START: checking for PCs...");
    object pc = GetNearestCreatureToLocation(
        CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, loc);
    if ( GetIsObjectValid(pc) )
    {
        PrintString("[web_lolth_death] DestructLoop - found " + GetName(pc) + ": continue");
        Earthquake(loc);
        MeteorSwarm(loc);
        // random implosion in region
        float x = 62.0 + 2.0*IntToFloat( Random(19) ); // 62-98 in 2m steps
        float y = 62.0 + 2.0*IntToFloat( Random(19) ); // 62 + 2*(0-18) = 62-98
        location rloc = Location(GetAreaFromLocation(loc), Vector(x, y, 0.0), 0.0);
        Implosion(rloc);
        // and another since the chance to be hit is really quite low
        x = 62.0 + 2.0*IntToFloat( Random(19) ); // 62-98 in 2m steps
        y = 62.0 + 2.0*IntToFloat( Random(19) ); // 62 + 2*(0-18) = 62-98
        rloc = Location(GetAreaFromLocation(loc), Vector(x, y, 0.0), 0.0);
        DelayCommand(3.0, Implosion(rloc));

        DelayCommand(6.0, DestructLoop(loc));
    }
    else
    {
        PrintString("[web_lolth_death] DestructLoop - found no PCs: terminate");
    }
}

// custom earthquake spell effect, from x0_s0_earthquake
// damage: 20d6, DC 30 reflex save
void Earthquake(location loc, int damageDice=20)
{
    //ActionCastSpellAtLocation(SPELL_EARTHQUAKE, loc, METAMAGIC_NONE, TRUE,
    //    PROJECTILE_PATH_TYPE_DEFAULT, TRUE);
    int nCasterLvl = damageDice;
    int nDamage;
    float fDelay;
    float nSize =  20.0; // big enough for whole central core
    effect eExplode = EffectVisualEffect(VFX_FNF_LOS_NORMAL_30);
    effect eVis = EffectVisualEffect(VFX_IMP_HEAD_NATURE);
    effect eDam;
    effect eShake = EffectVisualEffect(356);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eShake, OBJECT_SELF, RoundsToSeconds(6));
    object oTarget = GetFirstObjectInShape(SHAPE_CUBE, nSize, loc, FALSE, OBJECT_TYPE_CREATURE);
    while (GetIsObjectValid(oTarget))
    {
        fDelay = (10.0 + IntToFloat(Random(20)))/10.0; // 0.1 to 3.0
        nDamage = d6(nCasterLvl);
        nDamage = PRCGetReflexAdjustedDamage(nDamage, oTarget, 30, SAVING_THROW_TYPE_ALL);
        //Set the damage effect
        eDam = EffectDamage(nDamage, DAMAGE_TYPE_BLUDGEONING);
        // Apply effects to the currently selected target.
        DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDam, oTarget));
        //This visual effect is applied to the target object not the location as above.  This visual effect
        //represents the flame that erupts on the target not on the ground.
        DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oTarget));
        //Select the next target within the spell shape.
        oTarget = GetNextObjectInShape(SHAPE_CUBE, nSize, loc, FALSE, OBJECT_TYPE_CREATURE);
    }
}

// custom meteor swarm-ish spell effect, from nw_s0_metswarm
// damage: 10d6 fire, 10d6 magical, DC30 reflex or fortutude save
void MeteorSwarm(location loc, int damageDice=20)
{
    //ActionCastSpellAtLocation(SPELL_METEOR_SWARM, loc, METAMAGIC_NONE, TRUE,
    //    PROJECTILE_PATH_TYPE_DEFAULT, TRUE);
    int fireDamage;
    int magDamage;
    effect eFire;
    effect eMagical;
    effect eMeteor = EffectVisualEffect(VFX_FNF_METEOR_SWARM);

    float nSize =  20.0; // big enough for whole central core

    //Apply the meteor swarm VFX area impact
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eMeteor, loc);
    // TODO: apply this visual in 4-5 locations to make it larger
    location rloc = Location(GetAreaFromLocation(loc), Vector(70.0, 70.0, 0.0), 0.0);
    DelayCommand(0.25, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eMeteor, rloc));
    rloc = Location(GetAreaFromLocation(loc), Vector(90.0, 90.0, 0.0), 0.0);
    DelayCommand(1.75, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eMeteor, rloc));
    rloc = Location(GetAreaFromLocation(loc), Vector(90.0, 70.0, 0.0), 0.0);
    DelayCommand(3.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eMeteor, rloc));
    rloc = Location(GetAreaFromLocation(loc), Vector(70.0, 90.0, 0.0), 0.0);
    DelayCommand(4.75, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eMeteor, rloc));

    //Get first object in the spell area
    float fDelay;
    object oTarget = GetFirstObjectInShape(SHAPE_CUBE, nSize, loc, FALSE, OBJECT_TYPE_CREATURE);
    while(GetIsObjectValid(oTarget))
    {
        fDelay = (10.0 + IntToFloat(Random(20)))/10.0; // 0.1 to 3.0
        fireDamage = d6(damageDice/2);
        fireDamage = PRCGetReflexAdjustedDamage(fireDamage, oTarget, 30, SAVING_THROW_TYPE_FIRE);
        if (fireDamage > 0)
        {
            eFire = EffectDamage(fireDamage, DAMAGE_TYPE_FIRE);
            DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eFire, oTarget));
        }
        magDamage = d6(damageDice/2);
        if ( FortitudeSave(oTarget, 30, SAVING_THROW_TYPE_POSITIVE) > 0 )
            magDamage = magDamage/2;
        if (magDamage > 0)
        {
            eMagical = EffectDamage(magDamage, DAMAGE_TYPE_POSITIVE);
            DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eMagical, oTarget));

        }
        // next
        oTarget = GetNextObjectInShape(SHAPE_CUBE, nSize, loc, FALSE, OBJECT_TYPE_CREATURE);
    }
}

// just fire the std implosion spell script
// TODO: check save DC in-game
void Implosion(location loc)
{
    ActionCastSpellAtLocation(SPELL_IMPLOSION, loc, METAMAGIC_NONE, TRUE,
        PROJECTILE_PATH_TYPE_DEFAULT, TRUE);
}

