#include "nw_i0_generic"
#include "x0_i0_partywide"

//Note, this is to just affect the NPC in convo with the speaker

void main()
{
    // Get the PC in this conversation.
    object oPC = GetPCSpeaker();

    // Kill them.  Kill them all.
    SetIsTemporaryEnemy(oPC);
    DetermineCombatRound(oPC);
}
