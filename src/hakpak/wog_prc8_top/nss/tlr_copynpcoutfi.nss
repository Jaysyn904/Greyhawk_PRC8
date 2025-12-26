//::///////////////////////////////////////////////
//:: Tailor - Copy NPC Outfit TO PC
//:: tlr_copynpcoutfi.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 9, 2004
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"

int CompareAC(object oFirst, object oSecond);


void main()
{
    object oPC = GetPCSpeaker();
    object oNPCItem = GetItemInSlot(INVENTORY_SLOT_CHEST, OBJECT_SELF);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_CHEST, oPC);

    if (!CompareAC(oNPCItem, oPCItem)) {
        SendMessageToPC(oPC, "You may only copy the appearance of items with the same base AC values.");
        return;
    }

    if ( !TakeGoldForCopy(oPC, "outfit") )
        return;

    CopyItemAppearanceComplex(oNPCItem, oPCItem, oPC, INVENTORY_SLOT_CHEST);
}


int CompareAC(object oFirst, object oSecond) {
    int iFirstApp = GetItemAppearance(oFirst, ITEM_APPR_TYPE_ARMOR_MODEL, ITEM_APPR_ARMOR_MODEL_TORSO);
    int iSecondApp = GetItemAppearance(oSecond, ITEM_APPR_TYPE_ARMOR_MODEL, ITEM_APPR_ARMOR_MODEL_TORSO);

    string sFirstAC = GetCachedACBonus("parts_chest", iFirstApp);
    string sSecondAC = GetCachedACBonus("parts_chest", iSecondApp);

    return (StringToInt(sFirstAC) == StringToInt(sSecondAC));
}

