void main()
{
    object rope = OBJECT_SELF;
    object pc = GetLastUsedBy();
    string tag = "WP_" + GetTag(rope);
    object wp = GetNearestObjectByTag(tag);
    PrintString("[pir_rope_use] " + GetName(pc) + " -> " + GetTag(wp));
    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionJumpToObject(wp, FALSE));
    int i=1;
    object hench = GetHenchman(pc, i);
    while ( GetIsObjectValid(hench) )
    {
        AssignCommand(hench, ClearAllActions());
        AssignCommand(hench, ActionJumpToObject(wp, FALSE));
        i++;
        hench = GetHenchman(pc, i);
    }
}
