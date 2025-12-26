int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 34)
    return TRUE;

return FALSE;
}
