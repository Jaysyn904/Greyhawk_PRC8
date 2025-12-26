void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("GT_DukeKarll");

AssignCommand(oPC, ActionMoveToObject(GetObjectByTag("GT_DukeKarll")));

AssignCommand(oPC, SetFacingPoint(GetPosition(oTarget)));

AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_WORSHIP, 1.0f, 3.0f));

}


