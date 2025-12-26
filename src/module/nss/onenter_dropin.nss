void main()
{
    object oEnterer = GetEnteringObject();

    // Only fire once per creature.
    if ( GetLocalInt(OBJECT_SELF, "DO_ONCE_" + ObjectToString(oEnterer)) )
        return;
    SetLocalInt(OBJECT_SELF, "DO_ONCE_" + ObjectToString(oEnterer), TRUE);

    // Have the creature fly in.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectAppear(), oEnterer, 2.0);
    DelayCommand(1.2, SoundObjectPlay(GetNearestObjectByTag("Splashdown")));
    // The landing causes damage.
    int nDamage = d4(5);
    if ( GetLevelByClass(CLASS_TYPE_MONK, oEnterer) > 0 )
        nDamage = d6();
    DelayCommand(1.3, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectDamage(nDamage, DAMAGE_TYPE_BLUDGEONING),
                            oEnterer));
    DelayCommand(1.4, FloatingTextStringOnCreature("Landing is always the hardest part...",
                                                   oEnterer, FALSE));
}

