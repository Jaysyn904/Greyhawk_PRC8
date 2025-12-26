// TRUE: has war troll ring
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if (GetIsObjectValid(GetItemPossessedBy(pc, "fgj_wartrollring")))
        return TRUE;
    return FALSE;
}
