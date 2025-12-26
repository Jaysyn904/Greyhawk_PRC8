int StartingConditional()
{
    object rogan = GetObjectByTag("web_centaur");
    if ( GetLocalInt(rogan, "INBATTLE") )
        return TRUE;
    return FALSE;
}
