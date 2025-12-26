void main()
{
    effect eVFX;
    object oSelf = OBJECT_SELF;

    // Get the creature who triggered this event.
    object oPC = GetLastOpenedBy();

    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Have us cast Cloudkill.
    ActionCastSpellAtObject(SPELL_CLOUDKILL, oPC, METAMAGIC_ANY, TRUE);

    // Destroy an object (not fully effective until this script ends).

    eVFX = EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_ACID);
    DelayCommand(5.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSelf));
    DelayCommand(5.0, DestroyObject(oSelf, 3.0));
}

