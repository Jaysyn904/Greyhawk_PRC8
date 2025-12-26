//::///////////////////////////////////////////////
//:: Tailoring - Set Item
//:: tlr_setitem.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 9, 2004
//-- bloodsong adds restriction lists
//:: Edited by 420 for CEP where indicated
//:: The Krit consolidated repeated code
//:://////////////////////////////////////////////
#include "tlr_include"


//Get Spoken Clothing Part for CEP
string GetSpokenPart()
{
    int iCount = 0;
    int iMax = GetMatchedSubstringsCount();
    string sName;
    int iListen = GetListenPatternNumber();

    //Added DMFI support for CEP
    if ( iListen == 8888  ||
         iListen == 20600 )
        {
        while ( iCount < iMax )
            {
            sName = sName + GetMatchedSubstring(iCount);
            ++iCount;
            }
        }
    SetListening(OBJECT_SELF, FALSE);
    return sName;
}


void main()
{
    //Removed for CEP, GetSpokenPart function handles it now
    //SetListening(OBJECT_SELF, FALSE);

    object oPC = GetPCSpeaker();
    object oSelf = OBJECT_SELF;
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST);

    int nGender = GetGender(oSelf);
    int iToModify = GetLocalInt(oSelf, "ToModify");
    string s2DAFile = GetLocalString(OBJECT_SELF, "2DAFile");

    //int iNewApp = StringToInt(GetLocalString(OBJECT_SELF, "tlr_Spoken"));
    //Fixed the line above for CEP
    //-- this is set by the tlr_listenon script, which has to go in the creature conv slot
    int iNewApp = StringToInt(GetSpokenPart());
    if ( iNewApp < 0 )
        iNewApp = 0;
    string s2DA_ACBonus = GetCachedACBonus(s2DAFile, iNewApp);


    // Valid piece check
    while ( s2DA_ACBonus == TLR_SKIP  ||
            s2DA_ACBonus == TLR_FAIL  ||
            PartIsInvalid(iToModify, iNewApp, nGender) )
    {
        // Try the next appearance up.
        s2DA_ACBonus = GetCachedACBonus(s2DAFile, ++iNewApp);
        // If we hit the end of the file, cycle back to the beginning.
        if ( s2DA_ACBonus == TLR_FAIL )
            iNewApp = -1; // So that it increments to 0 next iteration.
    }

    // Copy/modify the item.
    object oNewItem = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, iToModify, iNewApp, TRUE);
    DestroyObject(oItem);
    ActionEquipItem(oNewItem, INVENTORY_SLOT_CHEST);
    ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0);

    // Feedback for the player:
    SendMessageToPC(oPC, "New Appearance: " + IntToString(iNewApp));
}

