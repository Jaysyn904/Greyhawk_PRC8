//Created by 420 for the CEP
//Reequip cloak to fix graphic bug
// Modified by The Krit

void main()
{
    object oCloak = GetItemInSlot(INVENTORY_SLOT_CLOAK, OBJECT_SELF);
    ActionUnequipItem(oCloak);
    DelayCommand(2.0, ActionEquipItem(oCloak, INVENTORY_SLOT_CLOAK));
    DelayCommand(3.0, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));
}

