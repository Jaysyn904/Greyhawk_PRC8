// TRUE: QuestState==3 aka FGJ started
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");

    // check if this PC has started the FGJ quest
    if (GetIsObjectValid(token) && GetLocalInt(token,"QuestState") == 3)
        return TRUE;

    return FALSE;
}
