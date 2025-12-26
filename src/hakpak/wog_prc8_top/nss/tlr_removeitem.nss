//::///////////////////////////////////////////////
//:: Tailoring - Remove Item
//:: tlr_removeitem.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 8, 2004
//-- bloodsong adds restriction lists
//-- The Krit simplified -- the conversation option says "remove", which is always appearance 0.
//:://////////////////////////////////////////////


void main()
{
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST);
    int iToModify = GetLocalInt(OBJECT_SELF, "ToModify");

    // Remove the specified part by setting its appearance to zero.
    object oNewItem = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iToModify, 0, TRUE);
    DestroyObject(oItem);
    DelayCommand(0.5, ActionEquipItem(oNewItem, INVENTORY_SLOT_CHEST));
    DelayCommand(0.6, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));
}

