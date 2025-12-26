// Returns TRUE if the fourth token has data (Altar of Worship convo).

int StartingConditional()
{
    return 4 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
