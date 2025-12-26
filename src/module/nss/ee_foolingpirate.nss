void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("EE_RiverPirate3");

AssignCommand(oTarget, ActionMoveToObject(GetObjectByTag("BrokeBroke")));

}
