// quest is not completed, and
// friendly with SW (opposite of c13)
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token, "pir_sw_shopper"))
        return FALSE;
    return TRUE;
}
