const string wptag = "WP_TEST_WEBCORE";
void main()
{
    object pc = GetPCSpeaker();
    object wp = GetWaypointByTag(wptag);
    if ( GetIsObjectValid(wp) )
        AssignCommand(pc, ActionJumpToObject(wp));
    else
        SendMessageToPC(pc, "Couldn't find " + wptag);
}

