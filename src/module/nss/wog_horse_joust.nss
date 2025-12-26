// change mounted phenotype from normal to jousting
// depending on the type of weapon equipped
#include "x2_inc_switches"
#include "wog_horse_inc"



void main()
{
    object oRider = OBJECT_SELF;

    if (!HorseGetIsMounted(oRider))
        return;

    object eItem = GetLocalObject(oRider, "EQUIP_ITEM");
    if (GetIsObjectValid(eItem))
    {
        PrintString("[wog_horse_joust] equip: " + GetName(eItem));
        if ( GetWeaponRanged(eItem) )
        {
            object creatorA = GetEffectCreatorObject(WOG_HORSE_ARCHERY_EFFECT);
            AssignCommand(creatorA, ApplyMountedArcheryPenalty(oRider));
        }
        DeleteLocalObject(oRider, "EQUIP_ITEM");
    }

    object uItem = GetLocalObject(oRider, "UNEQUIP_ITEM");
    if (GetIsObjectValid(uItem))
    {
        PrintString("[wog_horse_joust] unequip: " + GetName(uItem));
        if ( GetWeaponRanged(uItem) )
            RemoveMountedArcheryPenalty(oRider);
        DeleteLocalObject(oRider, "UNEQUIP_ITEM");
    }

    // check if we should switch to/from joust phenotype
    object wpn = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oRider);
    if ( !GetIsObjectValid(wpn) )
        return; // allows PCs to stay in joust mode and show shield without a weapon
    if (wpn != eItem)
        return; // some other item slot entirely
    int bJoust = GetIsJoustWpn(wpn);
    HorseSetPhenotype(oRider, bJoust);
}

