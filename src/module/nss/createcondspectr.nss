int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 15)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 15)||
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 15)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 15))
    return TRUE;

return FALSE;
}
