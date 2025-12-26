void main()
{
    object oSelf = OBJECT_SELF;
    object oEnterer = GetEnteringObject();


    // Flavor text.
    DelayCommand(1.5, FloatingTextStringOnCreature(
        "Your gut is wrenched as once again up becomes down.", oEnterer, FALSE));


    // Area settings:

    // Check for this being the first creature in the room.
    if ( !GetLocalInt(oSelf, "SomeoneEntered") )
    {
        // Avoid bad things in the entrance zone for a little while.
        DeleteLocalInt(GetNearestObjectByTag("SoulGem", GetEnteringObject()),
                       "RayCountup");
        // Initiate the Soul Gem's heartbeat.
        SetLocalInt(oSelf, "SomeoneEntered", TRUE);
    }

    // The rest of this script initializes the area.
    // Abort if we've already done it.
    if ( GetLocalInt(oSelf, "InitializeOnce") )
        return;
    SetLocalInt(oSelf, "InitializeOnce", TRUE);

    // Prepare the force field for the anticipated attack.
    object oShield = GetNearestObjectByTag("ForceField", oEnterer);
    SetLocalInt(oShield, "FF_PreviousHP", GetCurrentHitPoints(oShield));
    int nDamageType = 1;
    while ( nDamageType < DAMAGE_TYPE_BASE_WEAPON )
    {
        // Only physical damage is allowed.
        if ( nDamageType != DAMAGE_TYPE_SLASHING  &&
             nDamageType != DAMAGE_TYPE_PIERCING  &&
             nDamageType != DAMAGE_TYPE_BLUDGEONING )
            // Apply immunities to the force field.
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                                SupernaturalEffect(EffectDamageImmunityIncrease(nDamageType, 100)),
                                oShield);

        // Update the loop.
        nDamageType *= 2;
    }

}
