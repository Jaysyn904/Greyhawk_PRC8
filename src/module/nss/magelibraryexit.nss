#include "prc_x2_itemprop"
void main()
{

object oPC = GetExitingObject();

if (!GetIsPC(oPC)) return;

if (GetItemPossessedBy(oPC, "HoodofKnowledge")== OBJECT_INVALID)
   return;

object oItem;

oItem = GetItemInSlot(INVENTORY_SLOT_HEAD, oPC);

if (GetTag(oItem)=="HoodofKnowledge") DestroyObject(oItem);

oItem = GetFirstItemInInventory(oPC);

while (GetIsObjectValid(oItem))
   {
   if (GetTag(oItem)=="HoodofKnowledge") DestroyObject(oItem);

   oItem = GetNextItemInInventory(oPC);
   }
}
