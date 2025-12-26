//DM Wise 7-21-10 for ToEE
//Removes Statueness from creatures who come to life when certain
//conditions are met
//Script Name:  ee_garg_shift.nss

#include "hench_i0_ai"

void main()
{
    object oPC = GetLastOpenedBy();
    int nCount;

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;
    // Loop through the gargoyle "statues".
    for ( nCount = 0; nCount < 4; nCount++ )
    {
        object oStatue = GetObjectByTag("EE_Gargoyle", nCount);
        SetName(oStatue, "Gargoyle");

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
}
