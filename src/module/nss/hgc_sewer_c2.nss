int StartingConditional()
{
    object area = GetArea(GetPCSpeaker());
    if (GetTag(area) == "hgc_sewer")
        return TRUE;
    return FALSE ;
}
