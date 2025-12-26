// Returns TRUE if the second token has data (Altar of Worship convo).

int StartingConditional()
{
    return 2 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
