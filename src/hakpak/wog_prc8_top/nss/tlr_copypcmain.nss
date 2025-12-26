//::///////////////////////////////////////////////
//:: Tailoring - Copy Main Weapon
//:: tlr_copypcmain.nss
//:: Copyright (c) 2006 Stacy L. Ropella
//:://////////////////////////////////////////////
/*
    Copy the PC's main weapon to model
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
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oNPC);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);

    //Destroy anything the NPC may have in its right hand slot
    if(GetIsObjectValid(oWeapon))
        DestroyObject(oWeapon);

    //Create the PC's weapon on the NPC
    object oNPCItem = CopyItem(oPCItem, oNPC, TRUE);

    // Remove properties from oNPCItem (especially use-restrictions).
    // But keep those properties that could affect the appearance.
    // (The remaining properties get removed during the buy process.)
    itemproperty ipProperty = GetFirstItemProperty(oNPCItem);
    while(GetIsItemPropertyValid(ipProperty))
    {
        int iType = GetItemPropertyType(ipProperty);
        if ( iType != ITEM_PROPERTY_DAMAGE_BONUS                        &&
             iType != ITEM_PROPERTY_DAMAGE_BONUS_VS_ALIGNMENT_GROUP     &&
             iType != ITEM_PROPERTY_DAMAGE_BONUS_VS_RACIAL_GROUP        &&
             iType != ITEM_PROPERTY_DAMAGE_BONUS_VS_SPECIFIC_ALIGNMENT  &&
             iType != ITEM_PROPERTY_LIGHT                               &&
             iType != ITEM_PROPERTY_VISUALEFFECT )
        {
            RemoveItemProperty(oNPCItem, ipProperty);
        }
        ipProperty = GetNextItemProperty(oNPCItem);
    }

    //Equip the item
    DelayActionEquipItem(0.5, oNPC, oNPCItem, INVENTORY_SLOT_RIGHTHAND);
}

