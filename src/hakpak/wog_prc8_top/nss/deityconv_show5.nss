// Returns TRUE if the fifth token has data (Altar of Worship convo).

int StartingConditional()
{
    return 5 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
