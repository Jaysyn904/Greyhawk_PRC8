//::///////////////////////////////////////////////
//:: Tailor - Copy NPC Helmet TO PC
//:: tlr_copynpchelm.nss
//:://////////////////////////////////////////////
/*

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
    object oNPCItem = GetItemInSlot(INVENTORY_SLOT_HEAD, OBJECT_SELF);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_HEAD, oPC);

    if ( !TakeGoldForCopy(oPC, "helmet") )
        return;

    CopyItemAppearanceHybrid(oNPCItem, oPCItem, oPC, INVENTORY_SLOT_HEAD);
}

