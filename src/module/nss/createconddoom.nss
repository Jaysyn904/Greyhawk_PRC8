int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) <= 6) return FALSE;

return TRUE;
}

