//::///////////////////////////////////////////////
//:: TAILOR: symmetry, copy from the other side
//::                                           onconv mil_tailor
//:://////////////////////////////////////////////
/*
  is it symmetrical?
  read # from other side

*/
//:://////////////////////////////////////////////
//:: Created By: bloodsong
//-- cobbled from milambus's scripts
//-- milamBUS, one day, i'll learn his name right!
//--(i suck at names, k?)
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"


void main()
{
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST, OBJECT_SELF);
    int iToModify = GetLocalInt(OBJECT_SELF, "ToModify");

    //-- step zero: translate our toModify
    int iNewLook = GetSymmetricPart(iToModify);
    if ( iNewLook < 0 )
        return;   //-- not a symmetrical part

    int iNewApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iNewLook);
    object oNewItem = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iToModify, iNewApp, TRUE);
    DestroyObject(oItem);
    DelayActionEquipItem(0.5, OBJECT_SELF, oNewItem, INVENTORY_SLOT_CHEST);
}

