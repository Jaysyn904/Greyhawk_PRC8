// reward for defeating Jarl, complete FGJ quest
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
        if ( GetLocalInt(token, "QuestState") < 4 )
        {
            SendMessageToPC(pm, "Glacial Rift of the Frost Giant Jarl: complete!");
            SetLocalInt(token, "QuestState", 4);
            GiveXPToCreature(pm, 4000);
        }
        else
            SendMessageToPC(pm, "You have already been rewarded for this quest.");
        pm = GetNextFactionMember(pc, TRUE);
    }
}
