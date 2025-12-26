int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 19)
    return TRUE;

return FALSE;
}
