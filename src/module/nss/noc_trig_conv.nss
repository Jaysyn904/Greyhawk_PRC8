void main()
{
    object trigger = OBJECT_SELF;
    string conv = GetLocalString(trigger, "CONVERSATION");
    object pc = GetEnteringObject();
    PrintString("[noc_trig_conv] starting " + conv);
    ActionStartConversation(pc, conv);
}
