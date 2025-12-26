void main()
{
SetAssociateListenPatterns();
object oCaster = GetMaster(OBJECT_SELF);
int iCasterHD = GetHitDice(oCaster);
int iCha = GetAbilityModifier(ABILITY_CHARISMA,oCaster);
int iInt = GetAbilityModifier(ABILITY_INTELLIGENCE,oCaster);
int iAttackBonus = (iCasterHD+iCha+iInt);
if (iAttackBonus > 25)  {
int iNewAttack = (iAttackBonus - 25);
ApplyEffectToObject(DURATION_TYPE_PERMANENT,EffectAttackIncrease(iNewAttack,ATTACK_BONUS_MISC),OBJECT_SELF);
}
if (iAttackBonus < 25)  {
int iNewAttack2 = (25 - iAttackBonus);
ApplyEffectToObject(DURATION_TYPE_PERMANENT,EffectAttackDecrease(iNewAttack2,ATTACK_BONUS_MISC),OBJECT_SELF);
}
}
