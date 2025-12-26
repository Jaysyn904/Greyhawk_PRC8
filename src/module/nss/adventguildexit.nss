#include "prc_x2_itemprop"
void main()
{

object oPC = GetExitingObject();

if (!GetIsPC(oPC)) return;

if (GetItemPossessedBy(oPC, "glovesoftheweapo")== OBJECT_INVALID)
   return;

object oItem;

oItem = GetItemInSlot(INVENTORY_SLOT_ARMS, oPC);

if (GetTag(oItem)=="glovesoftheweapo") DestroyObject(oItem);

oItem = GetFirstItemInInventory(oPC);

while (GetIsObjectValid(oItem))
   {
   if (GetTag(oItem)=="glovesoftheweapo") DestroyObject(oItem);

   oItem = GetNextItemInInventory(oPC);
   }

}
