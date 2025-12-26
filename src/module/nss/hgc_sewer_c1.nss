int StartingConditional()
{
    object area = GetArea(GetPCSpeaker());
    if (GetTag(area) == "hgc_dungeon")
        return TRUE;
    return FALSE ;
}
