// Returns TRUE if the third token has data (Altar of Worship convo).

int StartingConditional()
{
    return 3 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
