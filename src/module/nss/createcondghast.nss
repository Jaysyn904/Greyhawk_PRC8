int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) > 2)||
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 11)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 11)||
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 11)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 11))
    return TRUE;

return FALSE;
}
