int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetItemPossessedBy(oPC, "RopeClimbing") == OBJECT_INVALID) return FALSE;

return TRUE;
}

