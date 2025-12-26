int StartingConditional()
{
    object rogan = GetObjectByTag("web_centaur");
    if ( GetLocalInt(rogan, "INBATTLE") )
        return FALSE;
    return ( GetIsObjectValid(rogan) && GetLocalInt(rogan, "ROGAN_LIVED") );
}
