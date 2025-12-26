int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 15)
    return TRUE;

return FALSE;
}
