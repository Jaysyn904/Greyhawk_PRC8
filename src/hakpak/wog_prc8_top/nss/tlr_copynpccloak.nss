//Created by 420 for the CEP
//Copy NPC cloak to PC cloak
//Based on script tlr_copynpchelm.nss by Stacy L. Ropella
// Modified By: The Krit

#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();
    object oNPCItem = GetItemInSlot(INVENTORY_SLOT_CLOAK, OBJECT_SELF);
    object oPCItem = GetItemInSlot(INVENTORY_SLOT_CLOAK, oPC);

    if ( !TakeGoldForCopy(oPC, "cloak") )
        return;

    CopyItemAppearanceHybrid(oNPCItem, oPCItem, oPC, INVENTORY_SLOT_CLOAK);
}

