// Action taken for SL_Bohdon: stop following pc

void main()
{
    // Save who we were following in case we need to refer to it later.
    SetLocalObject(OBJECT_SELF, "WAS_FOLLOWING", GetLocalObject(OBJECT_SELF, "FOLLOWING"));
    // No longer follow anyone.
    SetLocalObject(OBJECT_SELF, "FOLLOWING", OBJECT_INVALID);
}
