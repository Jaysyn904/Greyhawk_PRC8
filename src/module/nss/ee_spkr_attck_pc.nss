#include "nw_i0_generic"
#include "x0_i0_partywide"
//Note, this is to affect all members of the faction
void main()
{
    // Get the PC in this conversation.
    object oPC = GetPCSpeaker();

    // Now we hate PC & his cronies.
    AdjustReputationWithFaction(oPC, OBJECT_SELF, -100);

    // Kill them.  Kill them all.
    SetIsTemporaryEnemy(oPC);
    DetermineCombatRound(oPC);
}

