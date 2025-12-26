// vg_items_gone.nss (modified from vg_items_nearby.nss)
// Check a string list of item tags and return true if NONE of the items
// in the list are either in the speaking PC's party or directly in the
// current area (e.g. placeables or items on the ground).
// Note: This doesn't check the inventories of local containers.
// The list is a list of tags for the items. It is stored as a string
// called "QuestItemList" on the NPC the PC is talking to. Each tag in
// the list is separated from the others by a space, with no starting
// or ending spaces.

// *** Need to re-do logic of this for the NONE part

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
    int bItemsMissing = TRUE;
    int bThisItemMissing;

    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        bThisItemMissing = !GetIsItemPossessedByParty(oPC, sItemTag);
        // PrintString("vg_items_gone: After party check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bThisItemMissing = " + IntToString(bThisItemMissing) + ".");
        if ( bThisItemMissing )
            {
            oItem = GetNearestObjectByTag(sItemTag, oNPC);
            bThisItemMissing = bThisItemMissing  && !GetIsObjectValid(oItem);
            }
        bItemsMissing = bItemsMissing && bThisItemMissing;
        // PrintString("vg_items_nearby: After area check for item tag (#" + IntToString(i) + ") " + sItemTag + ", bThisItemMissing = " + IntToString(bThisItemMissing) + " and bItemsMissing = " + IntToString(bItemsMissing) + ".");
        i++;
        } while ( bItemsMissing && ( i < iNumItems ) );
    return bItemsMissing;
    }

