void main()
{
    object chest = OBJECT_SELF;
    object pc = GetLastUsedBy();
    PrintString("[pir_lostchestp] " + GetName(pc) + ", " + GetName(chest));

    SetLocalObject(pc, "PIR_LOSTCHEST", chest);
    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionStartConversation(pc, "pir_lostchest", FALSE, FALSE));
}
