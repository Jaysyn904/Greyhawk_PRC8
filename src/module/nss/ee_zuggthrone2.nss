//little script for those evil PCs who make it to throne to pry off gems
//summons a nasty demon when throne is disturbed

#include "nw_i0_generic"

void main()
{

    object oPC = GetLastDisturbed();
    if (!GetIsPC(oPC)) return;

    object oTarget;
    object oSpawn;
    location lTarget;
    oTarget = oPC;

    lTarget = GetLocation(oTarget);
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "zep_glabrezu", lTarget);
    oTarget = oSpawn;
    SetIsTemporaryEnemy(oPC, oTarget);
    AssignCommand(oTarget, ActionAttack(oPC));
    AssignCommand(oTarget, DetermineCombatRound(oPC));
    int nInt;
    nInt = GetObjectType(oTarget);
    DelayCommand(0.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
    EffectVisualEffect(VFX_FNF_SUMMON_GATE), GetLocation(oTarget)));

}
