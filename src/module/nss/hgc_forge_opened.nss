void main()
{
    object forge = OBJECT_SELF;
    object pc = GetLastOpenedBy();

    if (GetLocalInt(forge, "ACTIVE"))
    {
        AssignCommand(pc, ClearAllActions());
        effect me = EffectDamage(d6(6), DAMAGE_TYPE_MAGICAL);
        effect fe = EffectDamage(d6(6), DAMAGE_TYPE_FIRE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, me, pc);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, fe, pc);
    }
}
