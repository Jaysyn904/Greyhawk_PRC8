//::///////////////////////////////////////////////
//:: Tailoring - Copy Shield
//:: tlr_copyshield.nss
//::
//:://////////////////////////////////////////////
/*
    Copy the model's shield appearance to PC's shield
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
    object oNPCItem = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, OBJECT_SELF);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC);

    if ( !TakeGoldForCopy(oPC, "shield") )
        return;

    // Copy the appearance
    CopyItemAppearanceSimple(oNPCItem, oPCItem, oPC, INVENTORY_SLOT_LEFTHAND);
}

