// start FGJ quest, QuestState=3
void main()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if ( !GetIsObjectValid(token) )
        token = CreateItemOnObject("hgc_quest", pc);
    SetLocalInt(token, "QuestState", 3);
    SetDroppableFlag(token, FALSE);
}
