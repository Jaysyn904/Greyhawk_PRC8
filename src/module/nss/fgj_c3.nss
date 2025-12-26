// HD > 23
int StartingConditional()
{
    object pc = GetPCSpeaker();
    int hd = GetHitDice(pc);
    if (hd > 23)
        return TRUE;
    return FALSE;
}
