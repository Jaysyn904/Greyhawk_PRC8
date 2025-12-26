// "Text appears when" the PC speaker is a believer/follower of the NPC's deity.

#include "deity_include"

int StartingConditional()
{
    object oPC = GetPCSpeaker();
    int nDeity = GetDeityIndex(oPC);

    // Is the PC a (legal) member of the same religion as the NPC?
    return GetDeity(oPC) == GetDeity(OBJECT_SELF)  &&
           CheckClericAlignment(oPC, nDeity)       &&
           CheckClericRace(oPC, nDeity);
}

