// TRUE: pc does not have quest and HD <= 8
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if (GetIsObjectValid(token))
        return FALSE; // already has/had quest
    int hd = GetHitDice(pc);
    if (hd <= 8)
        return TRUE;
    return FALSE;
}
