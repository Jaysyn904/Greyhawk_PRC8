#include "se_stopswap_inc"


// -----------------------------------------------------------------------------
//  MAIN
// -----------------------------------------------------------------------------

// module event - OnPlayerEquipItem
// file name - se_stopswap_ei  v1.2
// Modified for WoG to fix the weapon portion. -- Krit
void main()
{
    object oItem = GetPCItemLastEquipped();
    object oPC = GetPCItemLastEquippedBy();

    // Get the affected inventory slot.
    int nSlot = GetSlotFromItem(oItem, oPC);

    // See if oItem is the key that will unlock nSlot.
    if( GetLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot)) == oItem )
    {
        // unlock the slot
        DeleteLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot));
        DeleteLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot));
    }
}
