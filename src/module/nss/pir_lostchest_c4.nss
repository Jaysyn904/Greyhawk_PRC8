// condition 4: no success
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    PrintString("[pir_lostchest_c4] " + GetName(pc) + ", " + GetName(chest));
    if ( !GetIsObjectValid(chest) )
    {
        SendMessageToPC(pc, "BUG (c4): failed to find chest placeable - please report");
        return FALSE;
    }
    if (GetLocalInt(chest, "Opened"))
        return FALSE;

    int exam = GetLocalInt(pc, "ExamineChestMax");
    if (exam)
        return FALSE;
    exam = GetLocalInt(pc, "ExamineChestMin");
    if (exam)
        return FALSE;
    // no successes: show this one
    return TRUE;
}
