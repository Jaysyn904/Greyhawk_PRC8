void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("GT_KeepDoor");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

}
