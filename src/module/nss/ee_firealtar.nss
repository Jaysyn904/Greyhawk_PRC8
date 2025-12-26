//DM Wise 7-21-10 for ToEE
//Removes Statueness from creatures who come to life when certain
//conditions are met

#include "hench_i0_ai"
#include "nw_i0_generic"

void main()
{
    object oPC = GetLastDisturbed();
    int nCount;

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    effect eStoneskinVFX = SupernaturalEffect(EffectVisualEffect(VFX_DUR_PROT_STONESKIN));
    // Loop through the Salamander "statues".
    for ( nCount = 0; nCount++; nCount < 4 )
    {
        object oStatue = GetObjectByTag("EE_Sala", nCount);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, eStoneskinVFX, oStatue);
        SetName(oStatue, "Salamander");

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
        DelayCommand(0.7, ChangeToStandardFaction(oStatue, STANDARD_FACTION_HOSTILE));
        DelayCommand(1.2, AssignCommand(oStatue, ActionAttack(oPC)));
        DelayCommand(1.3, AssignCommand(oStatue, DetermineCombatRound(oPC)));
    }
}
