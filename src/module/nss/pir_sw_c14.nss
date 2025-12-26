// pc speaker is on the witch hunt quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return (GetLocalInt(token, "pir_witch_quest") == 1);
}
