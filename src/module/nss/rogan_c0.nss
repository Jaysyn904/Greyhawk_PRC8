int StartingConditional()
{
    object pc = GetPCSpeaker();
    object rogan = GetObjectByTag("web_centaur");
    if ( GetLocalInt(rogan, "INBATTLE") )
        return FALSE;
    return ( !GetLocalInt(pc, "ROGAN_INTRO")
        && !GetLocalInt(rogan, "ROGAN_DIED")
        && !GetLocalInt(rogan, "ROGAN_LIVED") );
}
