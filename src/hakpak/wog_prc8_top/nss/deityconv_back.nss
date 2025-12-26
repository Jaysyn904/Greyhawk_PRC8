// Returns TRUE if were earlier deities listed.

int StartingConditional()
{
    return 0 < GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_Begin");
}
