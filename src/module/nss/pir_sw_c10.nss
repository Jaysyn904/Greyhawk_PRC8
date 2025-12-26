// PC is on the chest quest and needs a new token
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object swToken = GetItemPossessedBy(pc, "pir_sw_token");
    if ( GetIsObjectValid(swToken) )
        return FALSE;
    int paidBalix = GetLocalInt(pc, "BalixPaid");
    if (paidBalix)
        return FALSE;
    return TRUE; // need token
}
