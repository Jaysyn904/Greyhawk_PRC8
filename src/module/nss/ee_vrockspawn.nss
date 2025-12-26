#include "nw_i0_generic"

void main()
{
    object oPC = GetPCSpeaker();

    // Spawn a demon.
    location lTarget = GetLocation(GetWaypointByTag("EE_DemonSpawn1"));
    object oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_dmvrock", lTarget);
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMON_GATE), oSpawn));

    // Make the demon hostile.
    SetIsTemporaryEnemy(oPC, oSpawn);
    AssignCommand(oSpawn, ActionAttack(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));

    // An extra visual effect.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_DEMON_HAND), oPC);

    // Destroy [something] in a lightning flash.
    object oDestroy = GetObjectByTag("EE_AirTemple");
    DelayCommand(3.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_LIGHTNING_M), GetLocation(oDestroy)));
    DestroyObject(oDestroy, 6.0);
}

