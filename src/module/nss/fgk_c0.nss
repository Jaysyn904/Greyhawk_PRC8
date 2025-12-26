// TRUE: HD >= 24 and not on quest series
int StartingConditional()
{
    object pc = GetPCSpeaker();

    // check HD for starting FGK
    int hd = GetHitDice(pc);
    if (hd >= 24)
        return TRUE;
    return FALSE;
}

