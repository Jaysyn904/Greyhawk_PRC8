void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

int DoOnce = GetLocalInt(oPC, GetTag(OBJECT_SELF));

if (DoOnce==TRUE) return;

SetLocalInt(oPC, GetTag(OBJECT_SELF), TRUE);

FloatingTextStringOnCreature("The hair on your arms and neck suddenly tingles and stands straight up.", oPC);

effect eEffect;
eEffect = EffectDamage(2, DAMAGE_TYPE_ELECTRICAL, DAMAGE_POWER_ENERGY);

DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oPC));

object oTarget;
oTarget = oPC;

//Visual effects can't be applied to waypoints, so if it is a WP
//the VFX will be applied to the WP's location instead

int nInt;
nInt = GetObjectType(oTarget);

eEffect = EffectVisualEffect(VFX_COM_HIT_ELECTRICAL);

if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(1.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));

SendMessageToPC(oPC, "Someone or something generated some electricity around here.  Perhaps it's only that lightning storm you hear in the distance....");

}
