int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetItemPossessedBy(oPC, "glovesoftheweapo") == OBJECT_INVALID) return TRUE;

return FALSE;
}
