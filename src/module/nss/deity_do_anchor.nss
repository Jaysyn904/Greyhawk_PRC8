// "Actions taken": set the PC speaker's respawn location based on a local
// variable on the NPC speaker.

void main()
{
    // The name of the local variable read from OBJECT_SELF should match
    // that in deity_can_anchor.
    SetLocalInt(GetPCSpeaker(), "ResPointInt",
                GetLocalInt(OBJECT_SELF, "Temple_Respawn_Int"));
}

