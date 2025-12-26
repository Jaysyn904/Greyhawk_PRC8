//Put this OnEnter

void main()
{
    object oPC = GetEnteringObject();

    // Only need to respond to PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Adjust reputations.
    AdjustReputation(oPC, GetObjectByTag("NW_COMMALE"),    25);
    AdjustReputation(oPC, GetObjectByTag("GreyhawkGuard"), 25);

    // WoG standard area OnEnter script.
    ExecuteScript("anewonenter", OBJECT_SELF);
}

