#include "nw_i0_generic"
#include "x0_i0_partywide"

//This should work as the default Faction adjuster in OnPerceived events to make bad guys
//really dislike our heroes.

void main()
{
object oPC = GetLastPerceived();
    if (!GetIsPC(oPC)) return;
    if (!GetLastPerceptionSeen()) return;


    // Attack the PC.
    AdjustReputationWithFaction(oPC, OBJECT_SELF, -100);
    SetIsTemporaryEnemy(oPC, OBJECT_SELF);
    AssignCommand(OBJECT_SELF, ActionAttack(oPC));
}
