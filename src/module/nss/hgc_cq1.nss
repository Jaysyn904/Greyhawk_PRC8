// TRUE: QuestState==1
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 1)
        return TRUE;

    return FALSE;
}
