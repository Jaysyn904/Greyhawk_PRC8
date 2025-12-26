void main()
{
object oPC = GetLastOpenedBy();
if (GetIsPC(oPC)) return;
int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
if (DoOnce==TRUE) return;
SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);
object oTarget;
oTarget = GetObjectByTag("NW_ADANETH");
AssignCommand(oTarget, ClearAllActions());
AssignCommand(oTarget, ActionMoveToObject(GetObjectByTag("AdanethChest")));
AssignCommand(oTarget, ActionUnlockObject(GetObjectByTag("AdanethChest")));
AssignCommand(GetObjectByTag("AdanethChest"), ActionDoCommand(PlayAnimation( ANIMATION_PLACEABLE_OPEN )));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_ASHMTO002")));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_WBLMML002")));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("LesserAmuletofEvil")));
AssignCommand(oTarget, ActionEquipItem(GetObjectByTag("LesserAmuletofEvil"), INVENTORY_SLOT_NECK));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_AARCL006")));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("nw_it_mring024")));
AssignCommand(oTarget, ActionEquipItem(GetObjectByTag("nw_it_mring024"), INVENTORY_SLOT_RIGHTRING));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION005")));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION013")));
AssignCommand(oTarget, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION003")));
AssignCommand(oTarget, ActionEquipMostDamagingMelee());
AssignCommand(oTarget, ActionEquipMostEffectiveArmor());
AssignCommand(oTarget, ActionMoveToObject(GetObjectByTag("NW_PL_SH3Trap")));
AssignCommand(oTarget, ActionSpeakString("The men must be in the basement.  I'll help.  Look for the trap door."));
AssignCommand(oTarget, ActionForceFollowObject(oPC));
}

