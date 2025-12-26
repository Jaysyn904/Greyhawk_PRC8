// Returns TRUE if the eighth token has data (Altar of Worship convo).

int StartingConditional()
{
    return 8 <= GetLocalInt(OBJECT_SELF, ObjectToString(GetPCSpeaker()) + "_DeityList_LastToken");
}
