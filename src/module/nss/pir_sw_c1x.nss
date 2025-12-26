// PC has been introduced to Shipwreck and is too high
// level for a quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    // a previous version of this convo set pir_sw_intro to 2
    // so lets be lenient here
    if ( GetLocalInt(token,"pir_sw_intro") > 0 )
    {
        // level check
        int hd = GetHitDice(pc);
        if (hd >= 4)
            return TRUE;
    }
    return FALSE;
}
