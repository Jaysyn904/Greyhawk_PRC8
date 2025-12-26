// TRUE: has king snurre's helm
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if (GetIsObjectValid(GetItemPossessedBy(pc, "fgk_snurrescrown")))
        return TRUE;
    return FALSE;
}
