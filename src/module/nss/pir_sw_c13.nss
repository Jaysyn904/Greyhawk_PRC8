// PC successfully completed pirate/chest quest and gets to shop
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token, "pir_sw_shopper"))
        return TRUE;
    return FALSE;
}
