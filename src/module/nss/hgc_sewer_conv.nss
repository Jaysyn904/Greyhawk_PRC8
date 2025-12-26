const string CONVERSATION = "hgc_sewer";
void main()
{
    object pc = GetLastUsedBy();
    PrintString("[hgc_sewer_conv] starting conversation " + CONVERSATION + " with " + GetName(pc));
    ActionStartConversation(pc, CONVERSATION);
}
