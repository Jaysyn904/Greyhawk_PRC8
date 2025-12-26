//::///////////////////////////////////////////////
//:: FileName erythnuloption
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 10/30/2007 8:49:38 AM
//:://////////////////////////////////////////////
int StartingConditional()
{

    // Restrict based on the player's alignment
    if(GetAlignmentGoodEvil(GetPCSpeaker()) == ALIGNMENT_GOOD)
        return FALSE;
    if(GetAlignmentLawChaos(GetPCSpeaker()) == ALIGNMENT_LAWFUL)
        return FALSE;
    if((GetAlignmentGoodEvil(GetPCSpeaker()) == ALIGNMENT_NEUTRAL) &&
        (GetAlignmentLawChaos(GetPCSpeaker()) == ALIGNMENT_NEUTRAL))
        return FALSE;


    return TRUE;
}
