// TRUE: QuestState==6 aka FGK completed
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");

    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 6)
        return TRUE;

    return FALSE;
}
