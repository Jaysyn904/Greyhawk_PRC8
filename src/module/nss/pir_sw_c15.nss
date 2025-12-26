// pc speaker is on the zombie quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return (GetLocalInt(token, "pir_zombie_quest") == 1);
}
