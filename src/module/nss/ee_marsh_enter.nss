
void main()
{
    object deepWater = OBJECT_SELF;
    object creature = GetEnteringObject();

    // check for PC or ally, TODO: flying familiars should not be effected
    if ( !GetIsPC( GetFactionLeader(creature) ) )
        return;

    // stop here if the creature has freedom
    if ( GetIsImmune(creature, IMMUNITY_TYPE_MOVEMENT_SPEED_DECREASE) )
        return;

    if ( GetLocalInt(creature, "WPM_SLOWED") )
        return; // effect already applied?

    if ( GetIsPC(creature) )
        FloatingTextStringOnCreature("The marshland makes travel slow-going, and you have to contend with both mud and the brackish waters.", creature, FALSE);

    effect slowed = EffectMovementSpeedDecrease(50);

    // apply as temporary effect in case trigger exit script fails to fire, like
    // if the PC logs out unexpectedly
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, slowed, creature, 600.0));
    DelayCommand(1.2, SetLocalInt(creature, "WPM_SLOWED", TRUE));
}
