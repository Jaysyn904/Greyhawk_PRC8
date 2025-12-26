//Kravens Nasty Exit from sewers
#include "nw_i0_generic"

void main()
{

object oPC = GetPCSpeaker();

object oTarget;
object oSpawn;
location lTarget;
oTarget = GetWaypointByTag("dmw_obsiddrag_wp");

lTarget = GetLocation(oTarget);
oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_obsiddragon", lTarget);
oTarget = oSpawn;
SetIsTemporaryEnemy(oPC, oTarget);
AssignCommand(oTarget, ActionAttack(oPC));
AssignCommand(oTarget, DetermineCombatRound(oPC));

int nInt;
nInt = GetObjectType(oTarget);
if (nInt != OBJECT_TYPE_WAYPOINT) DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMONDRAGON), oTarget));
else DelayCommand(0.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMONDRAGON), GetLocation(oTarget)));

AssignCommand(GetObjectByTag("LadyKraven"), ActionSpeakString("Know that I-- Lady Kraven-- am the author of your tale of Death!", TALKVOLUME_SHOUT));

//oTarget = GetObjectByTag("ScarletBrother1");
//SetIsTemporaryEnemy(oPC, oTarget);
//AssignCommand(oTarget, ActionAttack(oPC));
//AssignCommand(oTarget, DetermineCombatRound(oPC));

//oTarget = GetObjectByTag("ScarletBrother2");
//SetIsTemporaryEnemy(oPC, oTarget);
//AssignCommand(oTarget, ActionAttack(oPC));
//AssignCommand(oTarget, DetermineCombatRound(oPC));

oTarget = GetObjectByTag("Glenda");
nInt = GetObjectType(oTarget);
ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oTarget));
DestroyObject(oTarget, 3.0);

oTarget = OBJECT_SELF;
nInt = GetObjectType(oTarget);
ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oTarget));
DestroyObject(oTarget, 3.5);





}

