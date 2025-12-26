//::///////////////////////////////////////////////
//:: Tailoring - Copy the PCs Helmet
//:: tlr_copypchelm.nss
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Stacy L. Ropella
//:: from Mandragon's mil_tailor
//:: Edited by 420 for the CEP where indicated
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();

    object oSourceHelm = GetItemInSlot(INVENTORY_SLOT_HEAD, oPC);
    object oHelm = GetItemInSlot(INVENTORY_SLOT_HEAD, OBJECT_SELF);

    CopyItemAppearanceHybrid(oSourceHelm, oHelm, OBJECT_SELF, INVENTORY_SLOT_HEAD);
}
