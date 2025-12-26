// Spawns pteranodons as players leave the Inverness Plane of Air.

#include "nw_i0_generic"

void main()
{
    object oTarget, oSpawn; // Used to spawn creatures.
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Only spawn one group of creatures at a time.
    if ( GetLocalInt(OBJECT_SELF, "Creatures_Spawned") )
        return;
    SetLocalInt(OBJECT_SELF, "Creatures_Spawned", TRUE);
    // Uncomment the next line if you want to reset this encounter after 5 minutes.
    DelayCommand(600.0, SetLocalInt(OBJECT_SELF, "Creatures_Spawned", FALSE));

    // Inform the player.
    FloatingTextStringOnCreature(
        "Halfway up the stairs, you hear the mighty flap of wings concealed within the mists.", oPC);

    // Dexterity check.
    if ( d20() < GetAbilityScore(oPC, ABILITY_DEXTERITY) )
        // Passed the check.
        FloatingTextStringOnCreature(
            "Suddenly, a strong gust of wind almost causes you to lose your footing on the stairs!", oPC);
    else
    {
        // Failed the check.
        FloatingTextStringOnCreature(
            "Suddenly, a strong gust of wind causes you to lose your footing on the stairs!", oPC);

        // Fall off the stairs.
        AssignCommand(oPC, ClearAllActions());
        AssignCommand(oPC, JumpToObject(GetWaypointByTag("WP_AirKnock")));
        DelayCommand(0.4, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                EffectDamage(d12(2), DAMAGE_TYPE_BLUDGEONING), oPC));
        DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                                EffectKnockdown(), oPC, 12.0));
    }

    // Spawn 3 creatures.
    int iCount = 0;
    while ( iCount++ < 3 )
    {
        oTarget = GetWaypointByTag("WP_Ptero" + IntToString(iCount));
        oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "gt_roc", GetLocation(oTarget));

        // Initiate an attack.
        SetIsTemporaryEnemy(oPC, oSpawn);
        AssignCommand(oSpawn, ActionAttack(oPC));
        AssignCommand(oSpawn, DetermineCombatRound(oPC));
    }
}

