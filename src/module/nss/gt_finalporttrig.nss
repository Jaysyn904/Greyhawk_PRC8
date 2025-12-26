void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

AssignCommand(oPC, ActionMoveToObject(GetObjectByTag("BL_RobPortal")));

AssignCommand(oPC, ActionPlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD));

ActionStartConversation(oPC, "gt_finalportal");

}
