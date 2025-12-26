// PC has been introduced to Shipwreck and is low
// enough level for a quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if ( GetLocalInt(token,"pir_sw_intro") == 1)
    {
        // level check
        int hd = GetHitDice(pc);
        if (hd < 4) // approp. level to start quests
            return TRUE;
    }
    return FALSE;
}
