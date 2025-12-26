void main()
{
object oPC;

if (!GetIsPC(GetItemActivatedTarget())
){

return;}

oPC = GetItemActivator();

object oTarget;
oTarget = oPC;

effect eEffect;
eEffect = EffectAbilityDecrease(ABILITY_STRENGTH, 4);

ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oTarget, 600.0f);

eEffect = EffectMovementSpeedIncrease(20);

ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oTarget, 600.0f);

}
