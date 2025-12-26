#include "se_stopswap_inc"


// -----------------------------------------------------------------------------
//  MAIN
// -----------------------------------------------------------------------------

// module event - OnPlayerUnEquipItem
// file name - se_stopswap_uei  v1.2
// Modified for WoG to fix the weapon portion. -- Krit
void main()
{
    object oItem = GetPCItemLastUnequipped();
    object oPC = GetPCItemLastUnequippedBy();

    // Pre-emptive abort: If oPC's appearance is not a standard PC appearance
    // type, oPC is/has just polymorphed which merges inventory slots  so no
    // need for restrictions on swapping items.
    if( GetAppearanceType(oPC) > LAST_PC_APPEARANCE_TYPE )
       return;

    // Pre-emptive abort: If oPC is not endagered, let equipment be swapped
    // freely.
    if ( GetSwapsAllowed(oPC) )
        return;

    // Get the affected inventory slot.
    int nSlot = GetSlotFromItem(oItem, oPC);

    // Check for a locked slot.
    // (A locked slot indicates that the unequip originated from this routine,
    // so it should be allowed no matter what. This prevents an infinite loop.)
    if( GetLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot)) )
        return;

    // Check for a slot that is not allowed to be changed in comabt.
    if( GetIsRestrictedSlot(nSlot) )
    {
        // Lock the slot and record the key.
        SetLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot), TRUE);
        SetLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot), oItem);

        // Force the PC to re-equip the item.
        AssignCommand(oPC, ActionEquipItem(oItem, nSlot));
        SendMessageToPC(oPC, "You cannot unequip " + GetName(oItem) + " this close to combat!");
    }
    // Check for a hand-held item (e.g. weapon) swap.
    else if( nSlot == INVENTORY_SLOT_RIGHTHAND  ||  nSlot == INVENTORY_SLOT_LEFTHAND )
    {
        // Make sure swap consequences are not already implemented, and they should be.
        if ( !GetLocalInt(oPC, VAR_SWAP_LOCK)  &&  UNEQUIP_WEAPON_PROVOKES_AOO )
        {
            // Flag an AoO being generated.
            SetLocalInt(oPC, VAR_SWAP_LOCK, TRUE);
            // Remove the flag after 2 seconds (1 attack flurry).
            DelayCommand(2.0, DeleteLocalInt(oPC, VAR_SWAP_LOCK));
            // Have oPC provoke an attack of opportunity.
            // Delayed so dual-wield weapon changes go through as expected.
            DelayCommand(0.1, AssignCommand(oPC, ProvokeAOO()));
            // Inform the player.
            SendMessageToPC(oPC, "Unequipping " + GetName(oItem) + " provokes attacks of opportunity!");
        }
    }
}
