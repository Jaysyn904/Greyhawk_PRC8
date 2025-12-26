// return TRUE if party does not possess the golem key
int StartingConditional()
{
    object leader = GetFactionLeader(GetPCSpeaker());
    object pc = GetFirstFactionMember(leader, TRUE);
    while ( GetIsObjectValid(pc) )
    {
        if ( GetIsObjectValid(GetItemPossessedBy(pc, "WPM_GolemKey")) )
            return FALSE;
        pc = GetNextFactionMember(leader);
    }
    return TRUE;
}
