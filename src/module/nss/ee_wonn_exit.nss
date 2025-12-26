#include "nw_i0_tool"
void main()
{

object oPC = GetPCSpeaker();

RewardPartyXP(100, oPC, TRUE);

ActionMoveToObject(GetObjectByTag("EE_StandardDoor1"));

object oTarget;
oTarget = GetObjectByTag("EE_Wonnilon");

DelayCommand(10.0, DestroyObject(oTarget, 0.0));

}

