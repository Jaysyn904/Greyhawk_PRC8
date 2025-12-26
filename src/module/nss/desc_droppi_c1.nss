// returns TRUE when PC is on the mushroom quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return GetLocalInt(pc, "DROPPI_QUEST");
}
