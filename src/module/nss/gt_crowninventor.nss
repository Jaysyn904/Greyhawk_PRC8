void main()
{

object oPC = GetPCSpeaker();
AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0f, 1.0f));

AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 3.0f));

object oTarget;
oTarget = GetObjectByTag("GT_ScorpCrown_Prop");

DestroyObject(oTarget, 0.0);

CreateItemOnObject("gt_scorpcrown", oPC);

}

