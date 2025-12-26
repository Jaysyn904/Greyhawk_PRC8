void main()
{

object oPC = GetPCSpeaker();

ActionMoveToObject(GetObjectByTag("GreenDragonStairsExit"));
ActionOpenDoor(GetObjectByTag("GreenDragonStairsExit"));
ActionSpeakString("Fare thee well.");
ActionPlayAnimation(ANIMATION_FIREFORGET_GREETING);

object oTarget;
oTarget = OBJECT_SELF;
int nInt;
nInt = GetObjectType(oTarget);
ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oTarget));

DestroyObject(oTarget, 7.0);

}
