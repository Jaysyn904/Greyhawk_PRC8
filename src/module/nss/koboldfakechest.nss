void main()
{
object oPC = GetLastUsedBy();
if (!GetIsPC(oPC)) return;
object oTarget = OBJECT_SELF;
AssignCommand(oTarget, ActionStartConversation(oPC, "fakechest"));
}
