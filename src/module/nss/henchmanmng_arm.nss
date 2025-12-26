//::///////////////////////////////////////////////
//:: FileName henchmanmng_arm
//:://////////////////////////////////////////////
//:: This script will cause the henchman to give the PC all their
//:: armor within a bag of holding. The PC will arrange the
//:: possessions, and then use dialog to give the bag back to the
//:: henchman.
//:://////////////////////////////////////////////
//:: Created By: Pausanias
//:://////////////////////////////////////////////

#include "hench_i0_generic"
#include "henchbagtype"
#include "prc_inc_racial"

void main()
{
    object oSelf = OBJECT_SELF;

    // This variable is checked for in dialogue. HenchmanInv = 1
    // means that the PC has the Henchman's inventory.
    SetLocalInt(oSelf, "HenchmanInv", 1);

    // Give the PC a bag of holding or other container.
    object oBag = CreateInventoryBag(GetPCSpeaker());

    ClearAllActions();

    // For some decency: we don't want the henchman to stand there
    // all naked (do we????), so we create a nice monk's outfit.
    object oDecency = GetLocalObject(oSelf, "Decency");
    if ( GetIsHumanoid(MyPRCGetRacialType(oSelf)) )
    {
        if ( !GetIsObjectValid(oDecency) )
        {
            oDecency = CreateItemOnObject("NW_CLOTH016");
            SetLocalObject(oSelf, "Decency", oDecency);
        }
        ActionEquipItem(oDecency, INVENTORY_SLOT_CHEST);
    }

    // First go through the backpack.
    object oItem = GetFirstItemInInventory();
    while (oItem != OBJECT_INVALID)
    {
        if (oItem != oDecency)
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
                AssignCommand(oSelf, ActionGiveItem(oItem, oBag));
                break;
            }
        }
        oItem = GetNextItemInInventory();
   }

    // Next go through all the equipped items. DO NOT transfer creature
    // items to the PC!
    int i;
    for(i = 0; i < NUM_INVENTORY_SLOTS; ++i)
    {
        oItem = GetItemInSlot(i);
        if (oItem != OBJECT_INVALID && oItem != oDecency)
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
                AssignCommand(oSelf, ActionGiveItem(oItem, oBag));
                break;
            }
        }
    }
}
