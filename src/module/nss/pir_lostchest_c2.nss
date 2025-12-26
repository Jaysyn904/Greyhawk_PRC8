// condition 2: examine for maximum details
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    PrintString("[pir_lostchest_c2] " + GetName(pc) + ", " + GetName(chest));
    if ( !GetIsObjectValid(chest) )
    {
        SendMessageToPC(pc, "BUG (c2): failed to find chest placeable - please report");
        return FALSE;
    }
    if (GetLocalInt(chest, "Opened"))
        return FALSE;

    int exam = GetLocalInt(pc, "ExamineChestMax");
    if (exam)
        return TRUE;
    // search again
    exam = GetIsSkillSuccessful(pc, SKILL_SEARCH, 18);
    SetLocalInt(pc, "ExamineChestMax", exam);
    return exam;
}
