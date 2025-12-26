int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 4)||
    (GetLevelByClass(CLASS_TYPE_PALEMASTER, oPC) >= 1)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 8))
    return TRUE;

return FALSE;
}
