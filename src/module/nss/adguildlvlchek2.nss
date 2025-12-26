int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetHitDice(oPC) <  20) return TRUE;

return FALSE;
}

