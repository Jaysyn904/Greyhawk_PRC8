//Created by 420 for the CEP
//Copy cloak from PC to Tailor
//Based on script tlr_copypcoutfit.nss by Jake E. Fitch
// Modified By: The Krit

#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();
    object oSourceCloak = GetItemInSlot(INVENTORY_SLOT_CLOAK, oPC);
    if ( oSourceCloak == OBJECT_INVALID )
        return;
    object oCloak = GetTailorCloak();

    CopyItemAppearanceHybrid(oSourceCloak, oCloak, OBJECT_SELF, INVENTORY_SLOT_CLOAK);
}

