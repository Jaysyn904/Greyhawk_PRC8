// level limit: taken fromm vars on the portal
// MinLevel=
// MaxLevel=

int getXPFromLevel(int level)
{
    return ((level * (level - 1)) / 2) * 1000;
}

int StartingConditional()
{
    object portal = OBJECT_SELF;
    int minLevel = GetLocalInt(portal, "MinLevel");
    int maxLevel = GetLocalInt(portal, "MaxLevel");
    object pc = GetPCSpeaker();
    int xpMin = getXPFromLevel(minLevel);
    int xpMax = getXPFromLevel(maxLevel);
    int xp = GetXP(pc);
    if ( xpMin <= xp && xp < xpMax )
        return TRUE;
    return FALSE;
}
