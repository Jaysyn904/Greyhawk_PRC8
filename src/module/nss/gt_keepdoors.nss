void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("StairExit");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

}
