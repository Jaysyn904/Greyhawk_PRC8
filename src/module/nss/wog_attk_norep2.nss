#include "nw_i0_generic"
#include "x0_i0_partywide"

void main()
{
    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Attack the PC.
    SetIsTemporaryEnemy(oPC);
    SetIsTemporaryEnemy(oPC, GetNearestObjectByTag("BarFighter2"));
    DetermineCombatRound(oPC);
    AssignCommand(GetNearestObjectByTag("BarFighter2"), DetermineCombatRound(oPC));
}
