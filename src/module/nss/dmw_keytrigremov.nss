
void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

if (GetItemPossessedBy(oPC, "DMW_CultKey")== OBJECT_INVALID)
   return;

object oItem;
oItem = GetFirstItemInInventory(oPC);

while (GetIsObjectValid(oItem))
   {
   if (GetTag(oItem)=="DMW_CultKey") DestroyObject(oItem);

   oItem = GetNextItemInInventory(oPC);
   }

FloatingTextStringOnCreature("The key you used to get here crumbles into dust!", oPC);

}

