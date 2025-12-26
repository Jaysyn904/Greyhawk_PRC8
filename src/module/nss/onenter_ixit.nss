void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs
    if ( !GetIsPC(oPC) )
        return;

    // Only fire once.
    if ( GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    // Spawn icki.. exity... ixkixikixikixikixy... prehistoric fish. :)
    object oSpawn;
    location lTarget;

    // The lair.
    lTarget = GetLocation(GetNearestObjectByTag("IxitLair"));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));
    // Head honcho
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "gt_ixix_ldr", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));

    // Waypoint 1
    lTarget = GetLocation(GetNearestObjectByTag("WP_Ixit1"));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));

    // Waypoint 2
    lTarget = GetLocation(GetNearestObjectByTag("WP_Ixit2"));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ixitxachitl", lTarget);
    AssignCommand(oSpawn, ActionAttack(oPC));
}

