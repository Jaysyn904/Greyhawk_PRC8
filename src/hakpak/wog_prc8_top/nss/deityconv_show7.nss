// Returns TRUE if the seventh token has data (Altar of Worship convo).

int StartingConditional()
{
    return 7 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
