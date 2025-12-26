//::///////////////////////////////////////////////
//:: Tailoring - Fix Clothing
//:: tlr_fixclothing.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 9, 2004
//-- stacy_19201325 added helmet functionality
//:: Edited by 420 for CEP, added cloak functionality
//:: Edited by The Krit, added animation, which seems to help
//:://////////////////////////////////////////////
void main()
{
    object oArmor = GetItemInSlot(INVENTORY_SLOT_CHEST, OBJECT_SELF);
    object oHelmet = GetItemInSlot(INVENTORY_SLOT_HEAD, OBJECT_SELF);
    object oCloak = GetItemInSlot(INVENTORY_SLOT_CLOAK, OBJECT_SELF);
    ActionUnequipItem(oArmor);
    ActionUnequipItem(oHelmet);
    ActionUnequipItem(oCloak);
    DelayCommand(2.0f, ActionEquipItem(oArmor, INVENTORY_SLOT_CHEST));
    DelayCommand(2.0f, ActionEquipItem(oHelmet, INVENTORY_SLOT_HEAD));
    DelayCommand(2.0f, ActionEquipItem(oCloak, INVENTORY_SLOT_CLOAK));

    DelayCommand(3.0f, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));
}
