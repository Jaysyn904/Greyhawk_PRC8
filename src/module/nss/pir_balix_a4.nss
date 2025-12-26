// action: speaker goes to seabattle area
const string TOKEN_TAG = "pir_sw_token";
void main()
{
    object balix = OBJECT_SELF;
    object pc = GetPCSpeaker();

    // if they have SW token, take it and set paid state
    // (for late party joiners)
    object tok = GetItemPossessedBy(pc, TOKEN_TAG);
    if (GetIsObjectValid(tok))
        DestroyObject(tok);
    SetLocalInt(pc, "BalixPaid", TRUE);

    object wp = GetObjectByTag("WP_pir_seabattle");
    if ( !GetIsObjectValid(wp) )
    {
        SendMessageToPC(pc, "Failed to find destination waypoint -- please report bug in forums.");
        return;
    }

    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionJumpToObject(wp));
}
