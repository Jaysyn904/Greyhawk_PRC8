//DM Wise
//7-18-10
//Script to Deal with those PCs who enter the Corridor of Water.  PCs receive a message
//and then are slowed as if moving through water, and take damage akin to Drown damage.

void main()
{

    object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;

    FloatingTextStringOnCreature("You feel as though you are walking in water, and a moist reek of seaweed and rotting fish pervades the air.", oPC, FALSE);

    // Slowed:
    effect eEffect = SupernaturalEffect(EffectSlow());
    PlaySound("as_na_splash1");
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FROST_S), oPC);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, 10.0);

    // Damage three seconds later:
    eEffect = EffectDamage(6, DAMAGE_TYPE_MAGICAL);
    DelayCommand(3.1, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oPC));
    DelayCommand(3.0, FloatingTextStringOnCreature("You feel as though you are drowning!", oPC, FALSE));
}

