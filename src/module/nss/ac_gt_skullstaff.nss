void main()
{
object oPC;

if (GetIsObjectValid(GetItemActivatedTarget())
){

SendMessageToPC(GetItemActivator(), "Improper use of item!");
return;}

oPC = GetItemActivator();

effect eEffect;
eEffect = EffectSummonCreature("gt_skeletalbgood", VFX_FNF_SUMMON_EPIC_UNDEAD, 1.0);

ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, 800.0);

}
