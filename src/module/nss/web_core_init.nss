
void DestroyPortal()
{
    object portal = GetObjectByTag("web_escape");
    object mist = GetObjectByTag("web_coremist");
    if ( GetIsObjectValid(portal) )
    {
        SetPlotFlag(portal, FALSE);
        DestroyObject(portal);
    }
    if ( GetIsObjectValid(mist) )
    {
        SetPlotFlag(portal, FALSE);
        DestroyObject(mist);
    }
}

void main()
{
    object lolth = GetObjectByTag("web_lolth");
    if ( GetIsObjectValid(lolth) )
    {
        PrintString("[web_core_init] found Lolth, removing old escape portal");
        DestroyPortal();
    }
    else
        PrintString("[web_core_init] did not find Lolth");
}
