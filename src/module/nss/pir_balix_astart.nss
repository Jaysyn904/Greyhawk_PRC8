// action start: depart from ruskis, lose token
const string TOKEN_TAG = "pir_sw_token";
void main()
{
    object balix = OBJECT_SELF;
    object pc = GetPCSpeaker();

    // if they have SW token, take it; otherwise: OK (already paid)
    object tok = GetItemPossessedBy(pc, TOKEN_TAG);
    if (GetIsObjectValid(tok))
        DestroyObject(tok);


    object wp, wpb;
    // if already had ship battle, go directly to island
    // TODO: check all PCs in party? nah
    if (GetLocalInt(pc, "PirateShipAttacked") )
        wp = GetObjectByTag("WP_pir_island");
    else
        wp = GetObjectByTag("WP_pir_shipahoy");

    object area = GetArea(pc);
    location dest = GetLocation(wp);
    object o = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(o) )
    {
        SetLocalInt(o, "BalixPaid", TRUE);
        if ( area == GetArea(o) ) // only jump those in same area
        {
            AssignCommand(o, ClearAllActions());
            AssignCommand(o, ActionJumpToLocation(dest));
        }
        o = GetNextFactionMember(pc, TRUE);
    }
}

