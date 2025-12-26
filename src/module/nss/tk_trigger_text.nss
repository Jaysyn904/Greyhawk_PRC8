// OnEnter script for flavor triggers -- it will float the contents of the
// trigger's local string "FloatingText" over anyone who enters (once per PC).
// This will be private text unless the local integer "FloatingPublic" is set
// on the trigger.

void main()
{
    object oEnterer = GetEnteringObject();
    object oSelf = OBJECT_SELF;

    // Only fire for PCs.
    if ( !GetIsPC(oEnterer) )
        return;

    // See if there is a message to display.
    string sMessage = GetLocalString(oSelf, "FloatingText");
    if ( sMessage == "" )
        // Nothing to do!
        return;

    // Only fire once per creature.
    if ( GetLocalInt(oSelf, "FloatingText_DoOnce_" + ObjectToString(oEnterer)) )
        return;
    SetLocalInt(oSelf, "FloatingText_DoOnce_" + ObjectToString(oEnterer), TRUE);

    // Float the message.
    FloatingTextStringOnCreature(sMessage, oEnterer, GetLocalInt(oSelf, "FloatingPublic"));
}
