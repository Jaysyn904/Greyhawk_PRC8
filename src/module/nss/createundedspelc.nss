int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) >= 2)||
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 10)||
    (GetLevelByClass(CLASS_TYPE_PALEMASTER, oPC) >= 1)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 15)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 14))
    return TRUE;

return FALSE;
}
