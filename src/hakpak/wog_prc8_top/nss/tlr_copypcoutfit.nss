//::///////////////////////////////////////////////
//:: Tailoring - Copy the PCs Outfit
//:: tlr_copypcoutfit.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 8, 2004
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();
    object oSource = GetItemInSlot(INVENTORY_SLOT_CHEST, oPC);
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST, OBJECT_SELF);

    CopyItemAppearanceComplex(oSource, oItem, OBJECT_SELF, INVENTORY_SLOT_CHEST);
}

