// TRUE if the PC is anchored at sotillion
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return (GetLocalInt(pc, "ResPointInt") == 5);
}
