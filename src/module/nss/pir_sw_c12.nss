// not opened the found chest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token, "pir_chest_quest") == 1)
    {
        //object chest = GetItemPossessedBy(pc, "pir_lostchest");
        object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
        if ( GetIsObjectValid(chest) )
            return !GetLocalInt(chest, "Opened");
    }
    return FALSE;
}
