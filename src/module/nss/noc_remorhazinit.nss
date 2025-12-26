
void main()
{
    ExecuteScript("x2_def_spawn", OBJECT_SELF);
    PrintString("[noc_remorhazinit] adding permanent 2d12+12 damage shield");
    effect e = EffectDamageShield(12, DAMAGE_BONUS_2d12, DAMAGE_TYPE_FIRE);
    e = SupernaturalEffect(e);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, e, OBJECT_SELF);
}
