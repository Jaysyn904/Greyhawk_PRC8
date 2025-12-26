void main()
{
    effect eVFX;
    effect eDamage;

    // Get the creature who triggered this event.
    object oPC = GetLastKiller();

    // We are really interested in the ultimate master of the killer.
    while ( GetMaster(oPC) != OBJECT_INVALID )
        oPC = GetMaster(oPC);

    // Only fire once.
    if ( GetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Cause damage.
    eDamage = EffectDamage(d6(), DAMAGE_TYPE_BLUDGEONING);
    eVFX = EffectVisualEffect(VFX_COM_CHUNK_STONE_MEDIUM);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);

    // Have text appear over the PC's head.
    FloatingTextStringOnCreature("The door explodes in a violent shower of stones and rock shards.", oPC);
}
