// "Actions taken" -- the PC speaker gives a tithe to the NPC speaker.

#include "deity_include"

void main()
{
    object oPC = GetPCSpeaker();

    // Safety check.
    int bHadGold = GetGold(oPC) >= 1000;

    // Pay the tithe.
    TakeGoldFromCreature(1000, oPC);

    // Consequences (but only if the player did not try to cheat the temple).
    if ( bHadGold )
        ShiftAlignmentTowardsDeity(oPC, GetDeityIndex(OBJECT_SELF));
}
