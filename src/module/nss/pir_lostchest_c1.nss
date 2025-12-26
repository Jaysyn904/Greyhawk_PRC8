// condition 1: chest has already been opened
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    int opened = GetLocalInt(chest, "Opened");
    PrintString("[pir_lostchest_c1] " + GetName(pc) + ", " + GetName(chest)
        + "," + IntToString(opened));
    if (GetIsObjectValid(chest))
        return opened;
    else
        SendMessageToPC(pc, "BUG (c1): failed to find chest placeable - please report");
    return FALSE;
}
