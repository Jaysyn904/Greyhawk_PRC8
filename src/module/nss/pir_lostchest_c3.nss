// condition 3: partial success, some info
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    PrintString("[pir_lostchest_c3] " + GetName(pc) + ", " + GetName(chest));
    if ( !GetIsObjectValid(chest) )
    {
        SendMessageToPC(pc, "BUG (c3): failed to find chest placeable - please report");
        return FALSE;
    }
    if (GetLocalInt(chest, "Opened"))
        return FALSE;

    int exam = GetLocalInt(pc, "ExamineChestMax");
    if (exam)
        return FALSE;
    exam = GetLocalInt(pc, "ExamineChestMin");
    if (exam)
        return TRUE;
    // search again
    exam = GetIsSkillSuccessful(pc, SKILL_SEARCH, 12);
    SetLocalInt(pc, "ExamineChestMin", exam);
    return exam;
}
