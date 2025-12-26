int StartingConditional()
{
    object pc = GetPCSpeaker();
    object chest = GetLocalObject(pc, "PIR_LOSTCHEST");
    if ( GetLocalInt(chest, "Opened") )
        return FALSE;
    return TRUE;
}
