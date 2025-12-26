void main()
{

object oPC = GetPCSpeaker();

ActionMoveToObject(GetObjectByTag("WP_GT_SirVeldan"));

AssignCommand(GetObjectByTag("GT_SirVeldan"), SetFacingPoint(GetPosition(oPC)));

}

