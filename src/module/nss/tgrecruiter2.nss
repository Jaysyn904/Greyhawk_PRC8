#include "prc_class_const"

int StartingConditional()
{
object oPC = GetPCSpeaker();

int iRogueLevels	=	GetLevelByClass(CLASS_TYPE_ROGUE, oPC)
					+	GetLevelByClass(CLASS_TYPE_BEGUILER, oPC)
					+	GetLevelByClass(CLASS_TYPE_FACTOTUM, oPC)
					+	GetLevelByClass(CLASS_TYPE_NINJA, oPC)
					+	GetLevelByClass(CLASS_TYPE_PSYCHIC_ROGUE, oPC)
					+	GetLevelByClass(CLASS_TYPE_SCOUT, oPC);


if (iRogueLevels!=0)
	return FALSE;					

/* if ((GetLevelByClass(CLASS_TYPE_ROGUE, oPC)!=0))
return FALSE; */

return TRUE;
}

