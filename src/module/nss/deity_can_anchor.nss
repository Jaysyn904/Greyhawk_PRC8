// "Text appears when" the NPC speaker is flagged as being able to anchor souls.

int StartingConditional()
{
    // The local variable name should match that in deity_do_anchor.
    return GetLocalInt(OBJECT_SELF, "Temple_Respawn_Int") != 0;
}

