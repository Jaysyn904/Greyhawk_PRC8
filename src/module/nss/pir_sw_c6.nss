// have reported scurvy jack to shipwreck
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token, "pir_witch_quest") == 3)
        return TRUE;
    return FALSE;
}
