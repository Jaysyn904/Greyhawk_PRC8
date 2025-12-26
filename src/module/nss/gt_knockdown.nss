void main()
{

object oPC = GetPCSpeaker();

AssignCommand(oPC, ActionMoveToObject(GetObjectByTag("GT_Cistern")));

AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0f, 1.0f));

object oTarget;
oTarget = oPC;

effect eEffect;
eEffect = EffectKnockdown();

DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oTarget, 3.0f));

SendMessageToPC(oPC, "Whew! That was close!");

}

