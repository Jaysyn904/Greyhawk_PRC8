void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = oPC;
int nInt;
nInt = GetObjectType(oTarget);

if (nInt != OBJECT_TYPE_WAYPOINT) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DIVINE_STRIKE_HOLY), oTarget);
else ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DIVINE_STRIKE_HOLY), GetLocation(oTarget));

CreateItemOnObject("ee_frostbrand", oPC);

oTarget = GetObjectByTag("EE_JusticePlaceable");
nInt = GetObjectType(oTarget);
ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_DISPEL_DISJUNCTION), GetLocation(oTarget));
DestroyObject(oTarget, 3.0);

}
