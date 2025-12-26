// OnEnter event handler for the dinicthys' stomach area.


// Stomach acid pseudo-heartbeat.
// Must be run by the area.
void GastricAcidPHB(object oTarget);


void main()
{
    // Feedback to whoever got swallowed.
    object oEnterer = GetEnteringObject();
    DelayCommand(1.0,
        FloatingTextStringOnCreature("You have been swallowed whole!", oEnterer, FALSE));

    // Restore the underwater penalties.
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectAttackDecrease(4)),
                        oEnterer);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectMovementSpeedDecrease(67)),
                        oEnterer);

    // Initiate the digestion process.
    DelayCommand(6.0, GastricAcidPHB(oEnterer));


    // The rest of this script initializes the area.
    if ( GetLocalInt(OBJECT_SELF, "InitializeOnce") )
        return;
    SetLocalInt(OBJECT_SELF, "InitializeOnce", TRUE);


    // Be sure this area is flagged as underwater.
    SetLocalInt(OBJECT_SELF, "UnderwaterArea", TRUE);

    // Prepare the stomach lining for the anticipated attack.
    object oStomach = GetNearestObjectByTag("StomachLining", oEnterer);
    int nDamageType = 1;
    while ( nDamageType < DAMAGE_TYPE_BASE_WEAPON )
    {
        // Only slashing and piercing damage is allowed.
        if ( nDamageType != DAMAGE_TYPE_SLASHING  &&
             nDamageType != DAMAGE_TYPE_PIERCING )
            // Apply immunities to the stomach lining.
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                                SupernaturalEffect(EffectDamageImmunityIncrease(nDamageType, 100)),
                                oStomach);

        // Update the loop.
        nDamageType *= 2;
    }
}


// Stomach acid pseudo-heartbeat.
// Must be run by the area.
void GastricAcidPHB(object oTarget)
{
    // Abort if no longer in the belly of the beast.
    if ( GetArea(oTarget) != OBJECT_SELF )
        return;

    // Let's not kick a dead horse....
    // (Don't abort because a raise might come along, but only bother with
    // the digestive damage this go around if not totally dead.)
    if ( GetCurrentHitPoints(oTarget) > -10 )
    {
        object oAcidSource = GetNearestObjectByTag("AcidSource", oTarget);
        if ( oAcidSource == OBJECT_INVALID )
            // Safety measure.
            oAcidSource = OBJECT_SELF;
        AssignCommand(oAcidSource, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                    EffectDamage(d6(), DAMAGE_TYPE_ACID),
                                    oTarget));
        // Visual effect:
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_NATURE), oTarget);
    }

    // Recursion.
    DelayCommand(6.0, GastricAcidPHB(oTarget));
}

