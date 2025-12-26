// PC has defeated the witch && discovered Scurvy Jack
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return (GetLocalInt(token, "pir_witch_quest") == 3);
}
