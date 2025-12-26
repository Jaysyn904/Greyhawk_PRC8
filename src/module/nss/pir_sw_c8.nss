// PC has found lost chest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetItemPossessedBy(pc, "pir_lostchest");
    if (GetIsObjectValid(chest))
        return TRUE;
    return FALSE;
}
