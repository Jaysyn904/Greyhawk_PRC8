// PC is on the chest quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token, "pir_chest_quest") == 1)
        return TRUE;
    return FALSE;
}
