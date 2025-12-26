//DM Wise 7-21-10 for ToEE
//Removes Statueness from creatures who come to life when certain
//conditions are met
//Script Name:  ee_harpy_shift

#include "hench_i0_ai"
#include "nw_i0_generic"

void main()
{
    object oPC = GetEnteringObject();

    int nCount;

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;
        int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
        if (DoOnce==TRUE) return;
        SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    // Loop through the Harpy "statues".
    for ( nCount = 0; nCount < 4; nCount++ )
    {
        object oStatue = GetObjectByTag("EE_Harpy", nCount);
        SetName(oStatue, "Harpy");

        // Remove any and all petrification.
        effect eLoop = GetFirstEffect(oStatue);
        while ( GetIsEffectValid(eLoop) )
        {
            if ( GetEffectType(eLoop) == EFFECT_TYPE_PETRIFY )
                RemoveEffect(oStatue, eLoop);
            eLoop = GetNextEffect(oStatue);
        }

        // Turn this into an enemy.
        SetPlotFlag(oStatue, FALSE);
        DelayCommand(0.5, ChangeToStandardFaction(oStatue, STANDARD_FACTION_HOSTILE));
        DelayCommand(1.0, AssignCommand(oStatue, ActionAttack(oPC)));
        DelayCommand(1.1, AssignCommand(oStatue, DetermineCombatRound(oPC)));
    }

    object oTarget;
    oTarget = GetObjectByTag("EE_FakeJackal1");
    int nInt;
    nInt = GetObjectType(oTarget);

        if (nInt != OBJECT_TYPE_WAYPOINT) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_GREEN), oTarget);
            else ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_GREEN), GetLocation(oTarget));
    DestroyObject(oTarget, 3.0);
    object oSpawn;
    location lTarget;
    oTarget = GetWaypointByTag("WP_EEJackal1");
    lTarget = GetLocation(oTarget);
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ee_jackalwere", lTarget);
    oTarget = oSpawn;
    SetIsTemporaryEnemy(oPC, oTarget);
    AssignCommand(oTarget, ActionAttack(oPC));
    AssignCommand(oTarget, DetermineCombatRound(oPC));
    nInt = GetObjectType(oTarget);
        if (nInt != OBJECT_TYPE_WAYPOINT) DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POLYMORPH), oTarget));
            else DelayCommand(0.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POLYMORPH), GetLocation(oTarget)));

    oTarget = GetObjectByTag("EE_FakeJackal2");
    nInt = GetObjectType(oTarget);
    if (nInt != OBJECT_TYPE_WAYPOINT) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_GREEN), oTarget);
    else ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_GREEN), GetLocation(oTarget));
    DestroyObject(oTarget, 3.0);
    oTarget = GetWaypointByTag("WP_EEJackal2");
    lTarget = GetLocation(oTarget);
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ee_jackalwere", lTarget);
    oTarget = oSpawn;
    SetIsTemporaryEnemy(oPC, oTarget);
    AssignCommand(oTarget, ActionAttack(oPC));
    AssignCommand(oTarget, DetermineCombatRound(oPC));
    nInt = GetObjectType(oTarget);
        if (nInt != OBJECT_TYPE_WAYPOINT) DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POLYMORPH), oTarget));
            else DelayCommand(0.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POLYMORPH), GetLocation(oTarget)));

}
