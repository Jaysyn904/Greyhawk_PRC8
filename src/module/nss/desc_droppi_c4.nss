// returns TRUE if the PC was rude to Droppi
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return GetLocalInt(pc, "RUDE_TO_DROPPI");
}
