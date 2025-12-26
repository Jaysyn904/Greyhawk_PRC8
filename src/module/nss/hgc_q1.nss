// start HGC quest
void main()
{
    object pc = GetPCSpeaker();
    object token = CreateItemOnObject("hgc_quest", pc);
    SetLocalInt(token, "QuestState", 1);
    SetDroppableFlag(token, FALSE);
}
