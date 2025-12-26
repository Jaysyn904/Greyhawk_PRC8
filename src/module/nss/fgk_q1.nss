// start FGK quest, QuestState=5
void main()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if ( !GetIsObjectValid(token) )
        token = CreateItemOnObject("hgc_quest", pc);
    SetLocalInt(token, "QuestState", 5);
    SetDroppableFlag(token, FALSE);
}
