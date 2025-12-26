// Returns TRUE if the sixth token has data (Altar of Worship convo).

int StartingConditional()
{
    return 6 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
