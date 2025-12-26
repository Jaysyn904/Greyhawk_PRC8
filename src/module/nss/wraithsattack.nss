#include "NW_I0_GENERIC"
#include "x0_i0_partywide"
void main()
{
object oPC = GetPCSpeaker();

object oWraith1 = GetObjectByTag("GT_RestlessWraith1");
object oWraith2 = GetObjectByTag("GT_RestlessWraith2");
object oWraith3 = GetObjectByTag("GT_RestlessWraith3");
object oWraith4 = GetObjectByTag("GT_RestlessWraith4");
object oWraith5 = GetObjectByTag("GT_RestlessWraith5");

ChangeToStandardFaction(oWraith1, STANDARD_FACTION_HOSTILE);
ChangeToStandardFaction(oWraith2, STANDARD_FACTION_HOSTILE);
ChangeToStandardFaction(oWraith3, STANDARD_FACTION_HOSTILE);
ChangeToStandardFaction(oWraith4, STANDARD_FACTION_HOSTILE);
ChangeToStandardFaction(oWraith5, STANDARD_FACTION_HOSTILE);

AssignCommand(oWraith1, DetermineCombatRound());
AssignCommand(oWraith2, DetermineCombatRound());
AssignCommand(oWraith3, DetermineCombatRound());
AssignCommand(oWraith4, DetermineCombatRound());
AssignCommand(oWraith5, DetermineCombatRound());

AssignCommand(oWraith1, ActionAttack(oPC));
AssignCommand(oWraith2, ActionAttack(oPC));
AssignCommand(oWraith3, ActionAttack(oPC));
AssignCommand(oWraith4, ActionAttack(oPC));
AssignCommand(oWraith5, ActionAttack(oPC));
}

