int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_PALEMASTER, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 9)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 9))
    return TRUE;

return FALSE;
}
