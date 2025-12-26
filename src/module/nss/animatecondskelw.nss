int StartingConditional()
{
object oPC = GetPCSpeaker();

if
    ((GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) > 5)||
    (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 5)||
    (GetLevelByClass(CLASS_TYPE_PALE_MASTER, oPC) > 5)||
    (GetLevelByClass(CLASS_TYPE_PALEMASTER, oPC) > 5)||
    (GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 5)||
    (GetLevelByClass(CLASS_TYPE_WIZARD, oPC) > 5))
    return TRUE;

return FALSE;
}
