void main()
{
    object oPC = GetEnteringObject();

    // ExecuteScript() is expensive. Only call it if we need to.
    if ( GetIsPC(oPC)  ||  GetIsPC(GetMaster(oPC)) )
        // Key (item) removal.
        ExecuteScript("oldcitykeys", OBJECT_SELF);


    if ( GetIsPC(oPC) )
        // WoG standard area OnEnter script.
        ExecuteScript("anewonenter", OBJECT_SELF);
}
