void main()
{
    object oTarget;
    effect eVFX;
    effect eDamage;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Cause damage.
    eDamage = EffectDamage(d3(), DAMAGE_TYPE_ELECTRICAL);
    eVFX = EffectVisualEffect(VFX_COM_HIT_ELECTRICAL);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);

    // Have text appear over the PC's head.
    FloatingTextStringOnCreature("Evil Laughter echoes throughout the chamber.", oPC);

    // Destroy an object (not fully effective until this script ends).

    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetObjectByTag("LarethsMirror");
    DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oTarget));
    DelayCommand(2.0, DestroyObject(oTarget, 3.0));
}
