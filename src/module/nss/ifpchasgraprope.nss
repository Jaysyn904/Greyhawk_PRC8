int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetItemPossessedBy(oPC, "crpi_graprope") == OBJECT_INVALID) return FALSE;

return TRUE;
}

