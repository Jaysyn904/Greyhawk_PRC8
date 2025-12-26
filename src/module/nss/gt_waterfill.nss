void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

AssignCommand(oPC, ActionMoveToObject(GetObjectByTag("GT_WaterPool")));

object oTarget;
oTarget = GetObjectByTag("GT_WaterPool");

AssignCommand(oTarget, ActionStartConversation(oPC, ""));

}
