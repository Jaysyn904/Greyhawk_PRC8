// reward for defeating King Snurre, complete FGK quest
void main()
{
    object pc = GetPCSpeaker();

    // mark quest completed for each party member, giving
    // a quest token if necessary
    object pm = GetFirstFactionMember(pc, TRUE);
    while (GetIsObjectValid(pm))
    {
        object token = GetItemPossessedBy(pm, "hgc_quest");
        if (!GetIsObjectValid(token))
            token = CreateItemOnObject("hgc_quest", pm);
        // only reward XP reward once per PC
        if ( GetLocalInt(token, "QuestState") < 6 )
        {
            SendMessageToPC(pm, "Hall of the Fire Giant King: complete!");
            SetLocalInt(token, "QuestState", 6);
            GiveXPToCreature(pm, 8000);
        }
        else
            SendMessageToPC(pm, "You have already been rewarded for this quest.");
        pm = GetNextFactionMember(pc, TRUE);
    }
}
