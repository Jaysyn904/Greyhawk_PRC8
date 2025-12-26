void main()
{

object oPC = GetPCSpeaker();

object oBigby = GetObjectByTag("GT_Bigby");
object oJallarzi   = GetObjectByTag("Jallarzi");
object oNystul = GetObjectByTag("GT_Nystul");
object oOtto = GetObjectByTag("GT_Otto");
object oTenser = GetObjectByTag("Tenser");

AssignCommand(oBigby, ActionWait(1.0));
AssignCommand(oBigby, ActionSpeakString("All together now-- Spells ready!"));
AssignCommand(oJallarzi, ActionWait(1.5));
AssignCommand(oJallarzi, ActionSpeakString("We are ready, Bigby!"));
AssignCommand(oNystul, ActionWait(2.5));
AssignCommand(oNystul, ActionSpeakString("Don't forget your wand this time, Otto"));
AssignCommand(oOtto, ActionWait(3.0));
AssignCommand(oOtto, ActionSpeakString("You never let me live that one down, eh Nystul?  It was one time, one time!"));
AssignCommand(oNystul, ActionWait(3.5));
AssignCommand(oNystul, ActionSpeakString("I'm just sayin'...."));
AssignCommand(oTenser, ActionWait(4.5));
AssignCommand(oTenser, ActionSpeakString("Would you two just get married already?"));
AssignCommand(oBigby, ActionWait(5.5));
AssignCommand(oBigby, ActionSpeakString("And now!"));

object oTarget;

oTarget = GetObjectByTag("GT_Otto");
int nInt;
nInt = GetObjectType(oTarget);
effect eEffect;
eEffect = EffectVisualEffect(VFX_IMP_UNSUMMON);
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(7.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(7.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));
DelayCommand(7.0, DestroyObject(oTarget, 7.0));

oTarget = GetObjectByTag("GT_Nystul");
nInt = GetObjectType(oTarget);
eEffect = EffectVisualEffect(VFX_IMP_UNSUMMON);
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(7.2, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(7.2, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));
DelayCommand(7.2, DestroyObject(oTarget, 7.2));

oTarget = GetObjectByTag("GT_Bigby");
nInt = GetObjectType(oTarget);
eEffect = EffectVisualEffect(VFX_IMP_UNSUMMON);
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(7.4, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(7.4, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));
DelayCommand(7.4, DestroyObject(oTarget, 7.4));

oTarget = GetObjectByTag("Tenser");
nInt = GetObjectType(oTarget);
eEffect = EffectVisualEffect(VFX_IMP_UNSUMMON);
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(7.6, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(7.6, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));
DelayCommand(7.6, DestroyObject(oTarget, 7.6));

oTarget = GetObjectByTag("Jallarzi");
nInt = GetObjectType(oTarget);
eEffect = EffectVisualEffect(VFX_IMP_UNSUMMON);
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(7.8, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(7.8, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));
DelayCommand(7.8, DestroyObject(oTarget, 7.8));

}
