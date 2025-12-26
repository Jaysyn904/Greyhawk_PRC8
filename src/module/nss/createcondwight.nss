int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 13)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 13)||
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 13)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 13))
    return TRUE;

return FALSE;
}
