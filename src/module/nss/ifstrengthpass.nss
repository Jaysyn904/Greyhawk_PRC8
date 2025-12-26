int StartingConditional()
{
object oPC = GetPCSpeaker();

int nRND = d20();

int nSTR = GetAbilityScore(oPC, ABILITY_STRENGTH, FALSE);

if (nSTR > nRND) return TRUE;

else return FALSE;
}

