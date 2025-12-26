void main()
{
    object oPC = GetPCSpeaker();

    // Pause the conversation.
    ActionPauseConversation();

    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE2, 1.0f, 1.0f));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 2.0f));

    // Find some holy water to take.
    object oWater = GetItemPossessedBy(oPC, "zep_holy_water");
    if ( oWater == OBJECT_INVALID )
        oWater = GetItemPossessedBy(oPC, "hc_holywater");
    if ( oWater == OBJECT_INVALID )
        oWater = GetItemPossessedBy(oPC, "X1_WMGRENADE005"); // Last because it has the most uses -- as a grenade or as a trap component.

    // Take one holy water item.
    if ( GetItemStackSize(oWater) > 1 )
        SetItemStackSize(oWater, GetItemStackSize(oWater)-1);
    else
        DestroyObject(oWater);

    // Resume the conversation.
    ActionResumeConversation();
}

