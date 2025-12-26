// TRUE: QuestState==4 aka FGJ completed
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");

    // check if this PC has started the FGJ quest
    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 4)
        return TRUE;

    return FALSE;
}
