// action 2: land on the island
void main()
{
    object balix = OBJECT_SELF;
    object spkr = GetPCSpeaker();
    object wp = GetObjectByTag("WP_pir_island");
    location dest = GetLocation(wp);
    object area = GetArea(spkr);
    object pc = GetFirstFactionMember(spkr, TRUE);
    while ( GetIsObjectValid(pc) )
    {
        if ( area == GetArea(pc) )
        {
            AssignCommand(pc, ClearAllActions());
            AssignCommand(pc, ActionJumpToLocation(dest));
        }
        pc = GetNextFactionMember(spkr, TRUE);
    }
}
