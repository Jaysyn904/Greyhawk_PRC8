void main()
{
    object oPC = GetPCSpeaker();

    // Jump to the jewel room.
    object oTarget = GetWaypointByTag("WP_JewelRoomPC");
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionJumpToObject(oTarget));
}

