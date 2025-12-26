// OnDistrubed script for placeables whose inventories should never change.

void main()
{
    object oItem = GetInventoryDisturbItem();
    object oPC = GetLastDisturbed();

    switch ( GetInventoryDisturbType() )
    {
        case INVENTORY_DISTURB_TYPE_ADDED:
                // Refuse the item.
                CopyItem(oItem, oPC, TRUE);
                DestroyObject(oItem);
                // Explain to the generous person.
                FloatingTextStringOnCreature("It doesn't want your item.", oPC);
                break;

        case INVENTORY_DISTURB_TYPE_REMOVED:
        case INVENTORY_DISTURB_TYPE_STOLEN:
                // Retrieve the item.
                CopyItem(oItem, OBJECT_SELF, TRUE);
                DestroyObject(oItem);
                // Yell at the thief.
                FloatingTextStringOnCreature("These books are for information, not gold.", oPC);
                break;
    }
}
