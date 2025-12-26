// "Text appears when" the PC speaker is a faithful cleric of the NPC's deity.

#include "deity_include"
#include "prc_inc_racial"

int StartingConditional()
{
    object oPC     = GetPCSpeaker();
    int nDeity = GetDeityIndex(oPC);

    // Is the PC a (legal) cleric of the same religion as the NPC?
    return (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 0 		|| 
			GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC) > 0) &&
           GetDeity(oPC) == GetDeity(OBJECT_SELF)       		&&
           CheckClericAlignment(oPC, nDeity)            		&&
           CheckClericRace(oPC, nDeity)                 		&&
           CheckClericDomains(oPC, nDeity);
}

