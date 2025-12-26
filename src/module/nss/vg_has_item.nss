// vg_has_item.nss
// Check that the speaking PC's party has ALL of the items on a list.
// That list is a list of tags for the items. It is stored as a string
// called "QuestItemList1" on the NPC the PC is talking to. Each tag in
// the list is separated from the others by a space, with no starting
// or ending spaces. Modified from Vuldricks original

#include "x0_i0_partywide"
#include "x0_i0_stringlib"

int StartingConditional()
    {
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    // the list of quest item tags
    string sItemList = GetLocalString(OBJECT_SELF,"QuestItemList1");
    string sItemTag;
    int iNumItems, i;
    int bItemsFound = TRUE;

    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        bItemsFound = bItemsFound && GetIsItemPossessedByParty(oPC, sItemTag);
        // PrintString("vg_has_items1a: After check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bItemsFound = " + IntToString(bItemsFound) + ".");
        i++;
        } while ( bItemsFound && ( i < iNumItems ) );
    return bItemsFound;
    }


