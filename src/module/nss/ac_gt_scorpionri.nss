void main()
{
object oPC;

if (GetIsObjectValid(GetItemActivatedTarget())
){

return;}

oPC = GetItemActivator();

effect eEffect;
eEffect = EffectSummonCreature("gt_greenscorpion", VFX_FNF_SUMMON_MONSTER_3, 4.0);

ApplyEffectToObject(DURATION_TYPE_PERMANENT, eEffect, oPC);

}

