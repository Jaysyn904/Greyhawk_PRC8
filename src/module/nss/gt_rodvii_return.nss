void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

if (GetItemPossessedBy(oPC, "MagicRodVII")== OBJECT_INVALID)
   return;

object oTarget;
oTarget = oPC;

//Visual effects can't be applied to waypoints, so if it is a WP
//the VFX will be applied to the WP's location instead

int nInt;
nInt = GetObjectType(oTarget);

if (nInt != OBJECT_TYPE_WAYPOINT) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_NATURES_BALANCE), oTarget);
else ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_NATURES_BALANCE), GetLocation(oTarget));

AssignCommand(GetObjectByTag("GT_Bigby"), ActionSpeakString("I must speak with you!"));

oTarget = GetObjectByTag("GT_Bigby");

AssignCommand(oTarget, ActionMoveToObject(oPC));

AssignCommand(oTarget, ActionPlayAnimation(ANIMATION_LOOPING_TALK_FORCEFUL, 1.0f, 1.0f));

AssignCommand(oTarget, ActionSpeakString("We haven't much time!"));

DelayCommand(2.0, AssignCommand(oTarget, ActionStartConversation(oPC, "gt_bigbys_aid")));

}
