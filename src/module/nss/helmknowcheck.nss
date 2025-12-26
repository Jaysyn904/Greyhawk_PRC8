int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetItemPossessedBy(oPC, "helmofknowledge") == OBJECT_INVALID) return TRUE;

return FALSE;
}
