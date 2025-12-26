int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetLevelByClass(CLASS_TYPE_PALEMASTER, oPC) <= 8) return FALSE;

return TRUE;
}


