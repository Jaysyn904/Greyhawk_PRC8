// Returns TRUE if the first token has data (Altar of Worship convo).

int StartingConditional()
{
    return 1 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
