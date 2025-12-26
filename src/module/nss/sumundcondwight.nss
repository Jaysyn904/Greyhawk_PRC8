int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 7)
    return TRUE;

return FALSE;
}
