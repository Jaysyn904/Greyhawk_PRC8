//::///////////////////////////////////////////////
//:: FileName henchmanfinish      v 0.9
//:://////////////////////////////////////////////
//:: This script will cause the henchman to get the items
//:: from the master's bag of holding (via henchmanxfer)
//::
//:://////////////////////////////////////////////
//:: Created By: Pausanias
//:: Created On: 6/28/2002 20:43:15
//:://////////////////////////////////////////////

#include "hench_i0_equip"
#include "hench_i0_henutil"
#include "henchbagtype"


void main()
{
    object oSelf = OBJECT_SELF;

    // This is the bag created by the henchmanmng* scripts.
    object oBag = GetInventoryBag();

    if (GetIsObjectValid(oBag))
    {
        object oItem = GetFirstItemInInventory(oBag);
        while ( oItem != OBJECT_INVALID )
        {
            CopyItem(oItem, oSelf, TRUE);
            DestroyObject(oItem);
            oItem = GetNextItemInInventory(oBag);
        }
        EquipItems(oBag); // This will also destroy the bag.
        SetLocalInt(oSelf, "HenchmanInv", 0);
        // Destroy the decency robe unless we're still wearing it.
        DelayCommand(2.0, DestroyDecency(TRUE));

        ClearWeaponStates();
        UnequipWeapons();
        DelayCommand(0.5, HenchEquipDefaultWeapons());
    }
}

