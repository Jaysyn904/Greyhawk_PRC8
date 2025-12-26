void main()
{
    // ExecuteScript() is expensive. Only call it if we need to.
    if ( GetIsPC(GetEnteringObject()) )
        // WoG standard area OnEnter script.
        ExecuteScript("anewonenter", OBJECT_SELF);

    // All enterees trigger comdefrep.
    ExecuteScript("comdefrep", OBJECT_SELF);
}
