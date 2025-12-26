
#include "prc_x2_itemprop"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;
    ExploreAreaForPlayer(GetArea(oPC), oPC);
    int invchek;
    for(invchek=0; invchek<14; invchek++)
        {
        object oEquip = GetItemInSlot(invchek,oPC);
        if(GetIsObjectValid(oEquip))
            {
                IPRemoveAllItemProperties(oEquip, DURATION_TYPE_TEMPORARY);
            }
        }
    // Check general Inventory and clear enchantments out.
    object oIteminv = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oIteminv))
        {
            IPRemoveAllItemProperties(oIteminv, DURATION_TYPE_TEMPORARY);
            oIteminv = GetNextItemInInventory(oPC);
        }

    if (GetItemPossessedBy(oPC, "HoodofKnowledge")== OBJECT_INVALID)
        {
        }
    else
        {
        object oTarget;
        oTarget = GetObjectByTag("HoodofKnowledge");
        DestroyObject(oTarget, 0.0);
        }

    if (GetItemPossessedBy(oPC, "gauntletsofthear")== OBJECT_INVALID)
        {
        }
    else
        {
        object oTarget;
        oTarget = GetObjectByTag("gauntletsofthear");
        DestroyObject(oTarget, 0.0);
        }

    if (GetItemPossessedBy(oPC, "glovesoftheweapo")== OBJECT_INVALID)
        {
        }
    else
        {
        object oTarget;
        oTarget = GetObjectByTag("glovesoftheweapo");
        DestroyObject(oTarget, 0.0);
        }

    if (GetItemPossessedBy(oPC, "thetwistingtunek")== OBJECT_INVALID)
        {
        }
    else
        {
        object oTarget;
        oTarget = GetObjectByTag("thetwistingtunek");
        DestroyObject(oTarget, 0.0);
        }

   effect eDispel = EffectDispelMagicAll(60);

   ApplyEffectToObject(DURATION_TYPE_INSTANT, eDispel, oPC);
}

