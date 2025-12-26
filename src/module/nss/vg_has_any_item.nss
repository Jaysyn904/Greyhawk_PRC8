// vg_has_any_item.nss
// Check that the speaking PC's party has any of the items on a list.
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
    // the list of quest item tags
    string sItemList = GetLocalString(OBJECT_SELF,"QuestItemList");
    string sItemTag;
    int iNumItems, i;
    int bItemsFound = FALSE;

    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        bItemsFound = bItemsFound || GetIsItemPossessedByParty(oPC, sItemTag);
        // PrintString("vg_has_items: After check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bItemsFound = " + IntToString(bItemsFound) + ".");
        i++;
        } while ( ( i < iNumItems ) && ( !bItemsFound ) );
    return bItemsFound;
    }
