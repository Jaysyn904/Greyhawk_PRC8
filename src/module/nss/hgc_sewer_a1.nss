void main()
{
    object pc = GetPCSpeaker();
    object wp = GetObjectByTag("HGC_SEWER_START");
    AssignCommand(pc, ActionJumpToObject(wp));
}

