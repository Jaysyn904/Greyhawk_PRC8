// action 3: return to ruskis
void main()
{
    object balix = OBJECT_SELF;
    object pc = GetPCSpeaker();
    object wp = GetObjectByTag("WP_pir_ruskis");
    location dest = GetLocation(wp);
    object area = GetArea(pc);
    object o = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(o) )
    {
        if ( area == GetArea(o) )
        {
            AssignCommand(o, ClearAllActions());
            AssignCommand(o, ActionJumpToLocation(dest));
        }
        o = GetNextFactionMember(pc, TRUE);
    }
}
