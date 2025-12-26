void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // WoG standard area OnEnter script.
    ExecuteScript("_ss_area_enter", OBJECT_SELF);

    // Reputation adjustments.
    AdjustReputation(oPC, GetObjectByTag("ZEP_DOGDOBERPUP"), 20);
    AdjustReputation(oPC, GetObjectByTag("GreyhawkGuard"),   20);
    AdjustReputation(oPC, GetObjectByTag("Brander"),         20);
}

