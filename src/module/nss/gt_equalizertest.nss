int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetAbilityScore(oPC, ABILITY_STRENGTH, TRUE) < 23) return FALSE;

if (!(GetAlignmentGoodEvil(oPC) == ALIGNMENT_NEUTRAL &&
    GetAlignmentLawChaos(oPC) == ALIGNMENT_NEUTRAL))
       return FALSE;

return TRUE;
}

