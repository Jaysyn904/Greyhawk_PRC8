// Returns TRUE if there are more deities to list.

int StartingConditional()
{
    object oSelf = OBJECT_SELF;
    object oPC = GetPCSpeaker();
    string sPCCode = ObjectToString(oPC);

    return GetLocalInt(oSelf, sPCCode + "_DeityList_Begin") +
           GetLocalInt(oSelf, sPCCode + "_DeityList_LastToken")
           < GetLocalInt(oSelf, sPCCode + "_DeityList_Count");
}
