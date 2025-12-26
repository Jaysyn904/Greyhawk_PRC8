// TRUE: 16 <= HD <= 23
int StartingConditional()
{
    object pc = GetPCSpeaker();
    // check HD for starting FGJ
    int hd = GetHitDice(pc);
    if (16 <= hd && hd <= 23)
        return TRUE;
    return FALSE;
}

