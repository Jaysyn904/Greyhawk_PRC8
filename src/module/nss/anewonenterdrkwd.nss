void main()
{
    // ExecuteScript() is expensive. Only call it if we need to.
    if ( GetIsPC(GetEnteringObject()) )
    {
        // WoG standard area OnEnter script.
        ExecuteScript("anewonenter", OBJECT_SELF);
        // Adjust forest creature reputation.
        ExecuteScript("adjustrepumfores", OBJECT_SELF);
    }
}

