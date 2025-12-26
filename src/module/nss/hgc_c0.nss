// TRUE: 8 < HD < 16
int StartingConditional()
{
    object pc = GetPCSpeaker();
    // check HD for starting HGC
    int hd = GetHitDice(pc);
    if (8 < hd && hd < 16)
        return TRUE;
    return FALSE;
}
