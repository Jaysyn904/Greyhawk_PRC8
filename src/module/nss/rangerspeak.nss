//::///////////////////////////////////////////////
//:: FileName rangerspeak
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 2/27/2007 12:46:34 AM
//:://////////////////////////////////////////////
#include "prc_class_const"

int StartingConditional()
{

	// Restrict based on the player's class
	int iPassed = 0;
	if(GetLevelByClass(CLASS_TYPE_RANGER, GetPCSpeaker()) >= 1)
		iPassed = 1;
	if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_DRUID, GetPCSpeaker()) >= 1))
		iPassed = 1;
	if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_TOTEMIST, GetPCSpeaker()) >= 1))
		iPassed = 1;
	if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_HEALER, GetPCSpeaker()) >= 1))
		iPassed = 1;	
	if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_SOULBORN, GetPCSpeaker()) >= 1))
		iPassed = 1;
	if((iPassed == 0) && (GetLevelByClass(CLASS_TYPE_FACTOTUM, GetPCSpeaker()) >= 1))
		iPassed = 1;
	if(iPassed == 0)
		return FALSE;

	// Make sure the player has the required skills
	if(!GetHasSkill(SKILL_ANIMAL_EMPATHY, GetPCSpeaker()))
		return FALSE;

	return TRUE;
}
