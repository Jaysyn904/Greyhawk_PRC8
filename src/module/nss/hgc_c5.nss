// HD > 15
int StartingConditional()
{
    object pc = GetPCSpeaker();
    int hd = GetHitDice(pc);
    if (hd > 15)
        return TRUE;
    return FALSE;
}
