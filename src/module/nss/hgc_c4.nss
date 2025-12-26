// TRUE: QuestState==2 (HGC complete)
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 2)
        return TRUE;
    return FALSE;
}
