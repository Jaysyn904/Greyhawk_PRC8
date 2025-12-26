void main()
{
    object pc = GetPCSpeaker();
    object wp = GetObjectByTag ("HGC_SEWER_EXIT");
    AssignCommand(pc, ActionJumpToObject(wp));
}

