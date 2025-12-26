// vg_items_nearby.nss (modified from vg_has_items.nss)
// Check a string list of item tags and return true if ALL items in the list
// are either in the speaking PC's party or directly in the current area
// (e.g. on the ground). Note: This doesn't check the inventories of local
// containers.
// That list is a list of tags for the items. It is stored as a string
// called "QuestItemList" on the NPC the PC is talking to. Each tag in
// the list is separated from the others by a space, with no starting
// or ending spaces.

#include "x0_i0_partywide"
#include "x0_i0_stringlib"

int StartingConditional()
    {
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    object oItem;
    // the list of quest item tags
    string sItemList = GetLocalString(OBJECT_SELF,"QuestItemList");
    string sItemTag;
    int iNumItems, i;
    int bItemsFound = TRUE;
    int bThisItemFound;

    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        bThisItemFound = GetIsItemPossessedByParty(oPC, sItemTag);
        // PrintString("vg_items_nearby: After party check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bThisItemFound = " + IntToString(bThisItemFound) + ".");
        if ( ! bThisItemFound )
            {
            oItem = GetNearestObjectByTag(sItemTag, oNPC);
            bThisItemFound = GetIsObjectValid(oItem);
            }
        bItemsFound = bItemsFound && bThisItemFound;
        // PrintString("vg_items_nearby: After area check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bThisItemFound = " + IntToString(bThisItemFound) + " and bItemsFound = " + IntToString(bItemsFound) + ".");
        i++;
        } while ( bItemsFound && ( i < iNumItems ) );
    return bItemsFound;
    }

