// OnDamaged event handler for the Soul Gem's force field.

void main()
{
    object oShield = OBJECT_SELF;
    object oDamager = GetLastDamager(oShield);

    // Need to track hit points because GetTotalDamageDealt() is unreliable
    // when two attacks hit in the same flurry.
    int nPrevious = GetLocalInt(oShield, "FF_PreviousHP");
    int nCurrent = GetCurrentHitPoints(oShield);

    if ( nPrevious > nCurrent )
    {
        // Damager takes the same amount of damage in return.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nPrevious - nCurrent), oDamager);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_HIT_ELECTRICAL), oDamager);
        // Record the new hit point total.
        SetLocalInt(oShield, "FF_PreviousHP", nCurrent);
    }
}

