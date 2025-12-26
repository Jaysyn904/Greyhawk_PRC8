// TRUE: QuestState==5 aka FGK started
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 5)
        return TRUE;
    return FALSE;
}
