#include "hench_i0_ai"
#include "nw_i0_spells"

void main()
{
 object oStatue = OBJECT_SELF;

    // Get the creature who triggered this event.
    object oPC = GetLastHostileActor();

    // Remove all effects of a specified type.
    SetPlotFlag(oStatue, FALSE);
    RemoveSpecificEffect(EFFECT_TYPE_PETRIFY, oStatue);

        DelayCommand(0.5, ChangeToStandardFaction(oStatue, STANDARD_FACTION_HOSTILE));
        DelayCommand(1.0, AssignCommand(oStatue, ActionAttack(oPC)));
        DelayCommand(1.1, AssignCommand(oStatue, DetermineCombatRound(oPC)));
}
