//::///////////////////////////////////////////////
//:: FileName henchmanmng_else
//:://////////////////////////////////////////////
//:: This script will cause the henchman to give the PC all their non-armor
//:: possessions within a bag of holding. The PC will arrange the
//:: possessions, and then use dialog to give the bag back to the
//:: henchman.
//:://////////////////////////////////////////////
//:: Created By: Pausanias
//:://////////////////////////////////////////////

#include "henchbagtype"

void main()
{
    object oSelf = OBJECT_SELF;

    // This variable is checked for in dialogue. HenchmanInv = 1
    // means that the PC has the Henchman's inventory.
    SetLocalInt(oSelf, "HenchmanInv", 1);

    // Give the PC a bag of holding or other container.
    object oBag = CreateInventoryBag(GetPCSpeaker());

    ClearAllActions();

    // First go through the backpack.
    object oItem = GetFirstItemInInventory();
    while (oItem != OBJECT_INVALID)
    {
        switch (GetBaseItemType(oItem))
        {
            case BASE_ITEM_ARMOR:
            case BASE_ITEM_CLOAK:
            case BASE_ITEM_BOOTS:
            case BASE_ITEM_HELMET:
            case BASE_ITEM_SMALLSHIELD:
            case BASE_ITEM_LARGESHIELD:
            case BASE_ITEM_TOWERSHIELD:
                break;
            case BASE_ITEM_DAGGER:
                // prevent pixie dagger from being given up
                if ( !GetDroppableFlag(oItem) )
                    break;

            default:
                AssignCommand(oSelf, ActionGiveItem(oItem, oBag));
                break;
        }
        oItem = GetNextItemInInventory();
    }

    // Next go through all the equipped items. DO NOT transfer creature
    // items to the PC!
    int i;
    for(i = 0; i < NUM_INVENTORY_SLOTS; ++i)
    {
        oItem = GetItemInSlot(i);
        if (oItem != OBJECT_INVALID)
        {
            switch (GetBaseItemType(oItem))
            {
                case BASE_ITEM_ARMOR:
                case BASE_ITEM_CLOAK:
                case BASE_ITEM_BOOTS:
                case BASE_ITEM_CREATUREITEM:
                case BASE_ITEM_CBLUDGWEAPON:
                case BASE_ITEM_CSLASHWEAPON:
                case BASE_ITEM_CSLSHPRCWEAP:
                case BASE_ITEM_CPIERCWEAPON:
                case BASE_ITEM_HELMET:
                case BASE_ITEM_SMALLSHIELD:
                case BASE_ITEM_LARGESHIELD:
                case BASE_ITEM_TOWERSHIELD:
                    break;
                case BASE_ITEM_DAGGER:
                    // prevent pixie dagger from being given up
                    if ( !GetDroppableFlag(oItem) )
                        break;

                default:
                    AssignCommand(oSelf, ActionGiveItem(oItem, oBag));
                    break;
            }
        }
    }
}

