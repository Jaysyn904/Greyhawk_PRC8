// reward for bringing back HGC message, complete HGC quest
// also take and reward for HGC head of not done already
#include "X0_I0_PARTYWIDE"
void main()
{
    object pc = GetPCSpeaker();
    object msg = GetItemPossessedByParty(pc, "hgc_message");
    object head = GetItemPossessedByParty(pc, "hgc_nosnra_head");


    if (GetIsObjectValid(msg))
    {
        int msgReward = 2000;
        int headReward = 0;
        DestroyObject(msg);
        if ( GetIsObjectValid(head) )
        {
            headReward = 2000;
            DestroyObject(head);
        }

        // mark quest completed for each party member, giving
        // a quest token if necessary
        object pm = GetFirstFactionMember(pc, TRUE);
        while (GetIsObjectValid(pm))
        {
            object token = GetItemPossessedBy(pm, "hgc_quest");
            if (!GetIsObjectValid(token))
                token = CreateItemOnObject("hgc_quest", pm);
            // only reward XP reward once per PC
            if ( !GetLocalInt(token, "HGC_HEAD") && headReward > 0 )
            {
                SetLocalInt(token, "HGC_HEAD", TRUE);
                GiveXPToCreature(pm, headReward);
            }
            else
                SendMessageToPC(pm, "You have been rewarded for returning Nosnra's head.");

            if ( GetLocalInt(token, "QuestState") < 2 )
            {
                SendMessageToPC(pm, "Steading of the Hill Giant Chief: complete!");
                SetLocalInt(token, "QuestState", 2);  // quest is complete
                GiveXPToCreature(pm, msgReward);
            }
            else
                SendMessageToPC(pm, "You have already been rewarded for this quest.");
            pm = GetNextFactionMember(pc, TRUE);
        }
    }
}
