// vg_take_advance.nss
// Combines the functions of vg_take_items and vg_quest_advance, so
// that extra lines needn't be added just to have the two "Actions
// Taken" slots needed to advance a quest and take quest items from
// the party.

#include "x0_i0_partywide"
#include "x0_i0_stringlib"
#include "pqj_inc"

void main()
    {
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    // the list of quest item tags
    string sItemList = GetLocalString(OBJECT_SELF,"QuestItemList");
    string sItemTag;
    int iNumItems, i;

    // Advance the quest and update the journal
    object oMod = GetModule();
    string szPlotID = GetLocalString(OBJECT_SELF,"Quest");
    string sQuestStatusLocalVar = "NW_JOURNAL_ENTRY"+szPlotID;
    int nQuestStatus = GetLocalInt(oPC,sQuestStatusLocalVar);
    AddPersistentJournalQuestEntry(szPlotID,nQuestStatus+1,oPC,TRUE,FALSE,FALSE);
    SetLocalInt(oMod,"NW_JOURNAL_ENTRY"+szPlotID,nQuestStatus+1);

    // turn quest items from the party
    iNumItems = GetNumberTokens(sItemList, " ");
    i = 0;
    do
        {
        sItemTag = GetTokenByPosition(sItemList, " ", i);
        RemoveItemFromParty(oPC, sItemTag);
        i++;
        } while ( i < iNumItems );
    }
