void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("MordsDoor");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

}
