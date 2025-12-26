//::///////////////////////////////////////////////
//:: FileName testing_gruumsh
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 4/6/2010 1:48:59 PM
//:://////////////////////////////////////////////
int StartingConditional()
{

	// Restrict based on the player's alignment
	if(GetAlignmentGoodEvil(GetPCSpeaker()) == ALIGNMENT_GOOD)
		return FALSE;
	if(GetAlignmentLawChaos(GetPCSpeaker()) == ALIGNMENT_LAWFUL)
		return FALSE;

	return TRUE;
}
