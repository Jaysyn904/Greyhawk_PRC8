// PC has not been introduced to Shipwreck
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return (GetLocalInt(token,"pir_sw_intro") == 0);
}
