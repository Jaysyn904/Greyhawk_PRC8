void main()
{
    object oPC = GetEnteringObject();

    if ( GetIsPC(oPC)  ||  GetIsPC(GetMaster(oPC)) )
        // Remove the key for Shipwreck's.
        DestroyObject(GetItemPossessedBy(oPC, "ShipwreckInnKey"));

    // ExecuteScript() is expensive. Only call it if we need to.
    if ( GetIsPC(oPC) )
        // WoG standard area OnEnter script.
        ExecuteScript("anewonenter", OBJECT_SELF);
}

