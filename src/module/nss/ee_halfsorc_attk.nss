#include "nw_i0_generic"
void main()
{

object oPC = GetLastOpenedBy();

if (!GetIsPC(oPC)) return;

AssignCommand(GetObjectByTag("EE_FellSorcerer"), ActionSpeakString("Intruders!  They must not interrupt my work!"));

object oTarget;
oTarget = GetObjectByTag("EE_FellSorcerer");

SetIsTemporaryEnemy(oPC, oTarget);

AssignCommand(oTarget, ActionAttack(oPC));

AssignCommand(oTarget, DetermineCombatRound(oPC));

oTarget = GetObjectByTag("EE_HalfBarbar");

SetIsTemporaryEnemy(oPC, oTarget);

AssignCommand(oTarget, ActionAttack(oPC));

AssignCommand(oTarget, DetermineCombatRound(oPC));

}

