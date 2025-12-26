void main()
{

object oPC = GetPCSpeaker();

ActionPlayAnimation(ANIMATION_FIREFORGET_BOW);

ActionMoveToObject(GetObjectByTag("MineExit66"));

ActionWait(10.0f);

object oTarget;
oTarget = OBJECT_SELF;

DelayCommand(12.0, DestroyObject(oTarget, 0.0));

}
