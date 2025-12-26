//Created by 420 for the CEP
//Equip Cloak
//Based on script tlr_equiphelm.nss by Stacy L. Ropella
//The Krit simplified

#include "tlr_include"


void main()
{
    object oCloak = GetTailorCloak();
    DelayActionEquipItem(0.5, OBJECT_SELF, oCloak, INVENTORY_SLOT_CLOAK);
}
