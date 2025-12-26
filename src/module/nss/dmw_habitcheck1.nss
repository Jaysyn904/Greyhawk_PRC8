
int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetTag(GetItemInSlot(INVENTORY_SLOT_CHEST, oPC))!="ScarletHabit2") return FALSE;

return TRUE;
}
