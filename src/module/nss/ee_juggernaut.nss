#include "hench_i0_ai"

void main()
{

    object oPC = GetLastHostileActor();
    if (!GetIsPC(oPC)) return;

        object oJuggernaut = GetObjectByTag("EE_Juggernaut");
        effect eDur = EffectVisualEffect(VFX_DUR_PROT_STONESKIN);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, eDur, oJuggernaut);
        effect eLoop=GetFirstEffect(oJuggernaut);


    while (GetIsEffectValid(eLoop))
        {
            if (GetEffectType(eLoop)==EFFECT_TYPE_PETRIFY)
            RemoveEffect(oJuggernaut, eLoop);
        eLoop=GetNextEffect(oJuggernaut);
        }
     SetName(oJuggernaut, "Juggernaut");
     SetPlotFlag(oJuggernaut,FALSE);
     DelayCommand(0.5, ChangeToStandardFaction(oJuggernaut, STANDARD_FACTION_HOSTILE));
     DelayCommand(1.0, AssignCommand(oJuggernaut, DetermineCombatRound(oPC)));
}
