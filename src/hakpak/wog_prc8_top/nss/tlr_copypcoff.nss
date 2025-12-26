//::///////////////////////////////////////////////
//:: Tailoring - Copy Shield
//:: tlr_copypcoff.nss
//:: Copyright (c) 2006 Stacy L. Ropella
//:://////////////////////////////////////////////
/*
    Copy the PC's shield to model
*/
//:://////////////////////////////////////////////
//:: Created By: Stacy L. Ropella
//:: Created On: January 29, 2006
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"


void main()
{
    object oNPC = OBJECT_SELF;
    object oPC = GetPCSpeaker();
    object oShield = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oNPC);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC);

    //Destroy anything the NPC may have in its left hand slot
    if(GetIsObjectValid(oShield))
        DestroyObject(oShield);

    //Create the PC's shield on the NPC
    object oNPCItem = CopyItem(oPCItem, oNPC, TRUE);

    // Remove item properties from oNPCItem (espcially use-restrictions).
    // But keep those properties that could affect the appearance.
    itemproperty ipProperty = GetFirstItemProperty(oNPCItem);
    while(GetIsItemPropertyValid(ipProperty))
    {
        int iType = GetItemPropertyType(ipProperty);
        if ( iType != ITEM_PROPERTY_LIGHT  &&  iType != ITEM_PROPERTY_VISUALEFFECT )
            RemoveItemProperty(oNPCItem, ipProperty);

        ipProperty = GetNextItemProperty(oNPCItem);
    }

    //Equip the item
    DelayActionEquipItem(0.5, oNPC, oNPCItem, INVENTORY_SLOT_LEFTHAND);
}

