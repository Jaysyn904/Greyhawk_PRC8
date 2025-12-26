int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 17)
    return TRUE;

return FALSE;
}
