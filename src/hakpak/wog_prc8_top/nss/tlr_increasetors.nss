//::///////////////////////////////////////////////
//:: Tailoring - Increase Torso
//:: tlr_increasetors.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 9, 2004
//-- bloodsong meddling and adding restriction values
//-- The Krit consolidated repeated code
//:://////////////////////////////////////////////
#include "tlr_include"


void main()
{
    object oPC = GetPCSpeaker();
    object oSelf = OBJECT_SELF;
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST);

    int nGender = GetGender(oSelf);
    int iToModify = GetLocalInt(oSelf, "ToModify");
    string s2DAFile = GetLocalString(oSelf, "2DAFile");
    int iFilter = GetLocalInt(oSelf, "TorsoFilter");

    int iNewApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iToModify);
    string s2DA_ACBonus;
    int iNewAC;

    // Valid piece check
    do {
        // Try the next appearance up.
        s2DA_ACBonus = GetCachedACBonus(s2DAFile, ++iNewApp);
        iNewAC = StringToInt(s2DA_ACBonus);
        //SendMessageToPC(oPC,"s2DA_ACBonus: " + s2DA_ACBonus);

        // If we hit the end of the file, cycle back to the beginning.
        if ( s2DA_ACBonus == TLR_FAIL )
            iNewApp = -1; // So that it increments to 0 next iteration.
    }
    while ( s2DA_ACBonus == TLR_SKIP  ||
            s2DA_ACBonus == TLR_FAIL  ||
            iNewAC != iFilter ||
            TorsoIsInvalid(iNewApp, nGender) );

    // Copy/modify the item.
    object oNewItem = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iToModify, iNewApp, TRUE);
    DestroyObject(oItem);
    ActionEquipItem(oNewItem, INVENTORY_SLOT_CHEST);
    ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0);

    // Feedback for the player:
    SendMessageToPC(oPC, "New Appearance: " + IntToString(iNewApp));
}

