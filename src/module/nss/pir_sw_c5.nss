// PC has the witch quest && party has defeated the witch
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token,"pir_witch_quest") == 2)
        return TRUE;
    return FALSE;
}
