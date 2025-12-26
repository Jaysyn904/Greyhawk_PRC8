//::///////////////////////////////////////////////
//:: Tailoring - Copy Main Weapon
//:: tlr_copymain.nss
//::
//:://////////////////////////////////////////////
/*
    Copy the model's weapon appearance to the
    PC's weapon
*/
//:://////////////////////////////////////////////
//:: Created By: Stacy L. Ropella
//:: from Mandragon's mil_tailor
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();
    object oNPCItem = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, OBJECT_SELF);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);

    if ( !TakeGoldForCopy(oPC, "weapon") )
        return;

    // Copy the appearance
    CopyItemAppearanceWeapon(oNPCItem, oPCItem, oPC, INVENTORY_SLOT_RIGHTHAND);
}

