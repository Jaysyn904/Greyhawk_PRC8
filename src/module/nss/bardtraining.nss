//::///////////////////////////////////////////////
//:: FileName bardtraining
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 5/26/2007 9:58:54 AM
//:://////////////////////////////////////////////
#include "prc_class_const"

int StartingConditional()
{
//:: Declare Major variables
	object oPC	=	GetPCSpeaker();
	int nBard	=	GetLevelByClass(CLASS_TYPE_BARD, oPC)
				+ GetLevelByClass(CLASS_TYPE_DIRGESINGER, oPC)
				+ GetLevelByClass(CLASS_TYPE_DRAGONSONG_LYRIST, oPC)
				+ GetLevelByClass(CLASS_TYPE_SUBLIME_CHORD, oPC)
				+ GetLevelByClass(CLASS_TYPE_VIRTUOSO, oPC);
	// Restrict based on the player's class
	if(nBard == 0)
		return FALSE;

	return TRUE;
}