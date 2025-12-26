// vg_take_items.nss
// Take from the speaking PC's party all of the items on a list.
// That list is a list of tags for the items. It is stored as a string
// called "QuestItemList" on the NPC the PC is talking to. Each tag in
// the list is separated from the others by a space, with no starting
// or ending spaces.

#include "x0_i0_partywide"
#include "x0_i0_stringlib"

void main()
    {
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    // the list of quest item tags
    string sItemList = GetLocalString(OBJECT_SELF,"QuestItemList");
    string sItemTag;
    int iNumItems, i;

    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        RemoveItemFromParty(oPC, sItemTag);
        i++;
        } while ( i < iNumItems );
    }
