void main()
{
    object oActor;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Have "NW_ADANETH" perform a sequence of actions.
    oActor = GetObjectByTag("NW_ADANETH");
    AssignCommand(oActor, ClearAllActions());
    AssignCommand(oActor, ActionMoveToObject(GetObjectByTag("AdanethChest")));
    AssignCommand(oActor, ActionUnlockObject(GetObjectByTag("AdanethChest")));
    AssignCommand(oActor, ActionWait(3.0));
    AssignCommand(oActor, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 4.0));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_ASHMTO002")));
    AssignCommand(oActor, ActionEquipItem(GetObjectByTag("NW_ASHMTO002"), INVENTORY_SLOT_LEFTHAND));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_WBLMML002")));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("LesserAmuletofEvil")));
    AssignCommand(oActor, ActionEquipItem(GetObjectByTag("LesserAmuletofEvil"), INVENTORY_SLOT_NECK));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_AARCL006")));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("nw_it_mring024")));
    AssignCommand(oActor, ActionEquipItem(GetObjectByTag("nw_it_mring024"), INVENTORY_SLOT_RIGHTRING));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION005")));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION013")));
    AssignCommand(oActor, ActionPickUpItem(GetObjectByTag("NW_IT_MPOTION003")));
    AssignCommand(oActor, ActionEquipMostDamagingMelee());
    AssignCommand(oActor, ActionEquipMostEffectiveArmor());
    AssignCommand(oActor, ActionWait(3.0));
    AssignCommand(oActor, ActionSpeakString("The men must be in the basement.  I'll help! Be careful!"));

    AssignCommand(oActor, ActionForceFollowObject(oPC));
}


