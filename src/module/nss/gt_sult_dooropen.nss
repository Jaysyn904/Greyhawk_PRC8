void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("GT_ToThronerock");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

}

