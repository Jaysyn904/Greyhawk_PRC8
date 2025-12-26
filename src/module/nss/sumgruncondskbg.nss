int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 19)
    return TRUE;

return FALSE;
}
