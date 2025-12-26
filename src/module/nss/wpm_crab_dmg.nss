
const string LARGE_CRAB = "wpm_crab_large";
const string HUGE_CRAB = "wpm_crab_huge";

void main()
{
    ExecuteScript("nw_c2_default6", OBJECT_SELF);

    object crab = OBJECT_SELF;


    if ( GetCurrentHitPoints(crab) > GetMaxHitPoints()/2)
        return;

    // make sure we only do this once
    if (GetLocalInt(crab, "CRAB_CALL"))
        return;
    SetLocalInt(crab, "CRAB_CALL", TRUE);

    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_HOWL_WAR_CRY), crab);

    object enemy = GetLastDamager();

    if ( GetAssociateType(enemy) != ASSOCIATE_TYPE_NONE )
        enemy = GetMaster(enemy);

    int lvl = GetLevelByPosition(1,enemy)
        + GetLevelByPosition(2, enemy)
        + GetLevelByPosition(3, enemy);

    int offset = 0;
    if (lvl > 20)
        offset = 2;
    if (lvl > 24)
        offset = 4;

    int partySize = 0;
    object mem = GetFirstFactionMember(enemy, FALSE);
    while ( GetIsObjectValid(mem) )
    {
        partySize++;
        mem = GetNextFactionMember(enemy, FALSE);
    }

    // call some lesser crabs to join fight
    int n = d4() + partySize;
    int i;
    for (i=0; i<n; i++)
    {
        string rr = LARGE_CRAB;
        if (d4() + offset > 4)
            rr = HUGE_CRAB; // never for lvl < 20, 50% for 21-24, 100% 25+

        string tag = "WP_CrabCall_" + IntToString(d8());
        object wp = GetObjectByTag(tag);
        location loc = GetLocation(wp);
        object c = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(rr), loc);
        // pick nearest PC and attack
        object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, c);
        AssignCommand(c, ActionAttack(nearestPC));
    }

}
