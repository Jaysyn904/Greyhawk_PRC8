//Fires an Earthquake by using an invisible object caster.  Ideally, I would
//prefer an area hb script that fired off Earthquakes every 5 turns in area centered
//on PC's group, but I haven't figured out how to do that yet

void main()
{
    effect eEffect;
    effect eVFX;
    effect eDamage;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Cause damage.
    eDamage = EffectDamage(d6(), DAMAGE_TYPE_BLUDGEONING);
    eVFX = EffectVisualEffect(137);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);

    // Apply an effect.
    eEffect = EffectKnockdown();
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, 10.0);

    // Send a message to the player's chat window.
    DelayCommand(2.0, SendMessageToPC(oPC, "The walls and ceilings of this cavern appear to be collapsing almost at random."));
}

