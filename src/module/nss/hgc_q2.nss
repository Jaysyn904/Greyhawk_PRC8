// reward for bringing back HGC head
#include "X0_I0_PARTYWIDE"
void main()
{
    object pc = GetPCSpeaker();
    object head = GetItemPossessedByParty(pc, "hgc_nosnra_head");
    if (GetIsObjectValid(head))
    {
        DestroyObject(head);
        int reward = 2000;

        object pm = GetFirstFactionMember(pc, TRUE);
        while (GetIsObjectValid(pm))
        {
            object token = GetItemPossessedBy(pm, "hgc_quest");
            if (!GetIsObjectValid(token))
            {
                token = CreateItemOnObject("hgc_quest", pm);
                SetLocalInt(token, "QuestState", 1); // init
            }
            // only allow head xp reward once per PC
            if ( !GetLocalInt(token, "HGC_HEAD") )
            {
                SetLocalInt(token, "HGC_HEAD", TRUE);
                GiveXPToCreature(pm, reward);
            }
            else
                SendMessageToPC(pm, "You have already been rewarded for returning Nosnra's head.");
            pm = GetNextFactionMember(pc, TRUE);
        }
    }
}
