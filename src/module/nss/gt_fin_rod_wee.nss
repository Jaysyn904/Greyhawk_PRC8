void main()
{

object oPC = GetPCSpeaker();
object oItem;

oItem = GetFirstItemInInventory(oPC);
while (GetIsObjectValid(oItem))
   {
   if (GetTag(oItem)=="MagicRodVII") DestroyObject(oItem);
   oItem = GetNextItemInInventory(oPC);
   }

oItem = GetFirstItemInInventory(oPC);
while (GetIsObjectValid(oItem))
   {
   if (GetTag(oItem)=="RodofSevenPartsVI") DestroyObject(oItem);
   oItem = GetNextItemInInventory(oPC);
   }
ClearAllActions();
ActionPauseConversation();

ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 2.0f);
ActionWait(1.0);
ActionSpeakString("This will take a second....");

object oTarget;
oTarget = OBJECT_SELF;

ActionCastFakeSpellAtObject(SPELL_MORDENKAINENS_DISJUNCTION, oTarget, PROJECTILE_PATH_TYPE_DEFAULT);
//having more than one Fake spell tends to disturb the Force.  What spell better than Mord's Dis for this occasion?//
int nInt;
nInt = GetObjectType(oTarget);

effect eEffect;
eEffect = EffectVisualEffect(VFX_IMP_RESTORATION_GREATER);
//the Idea here was to add an extra visual flair, and time it about the same time as Fake Spell
if (nInt != OBJECT_TYPE_WAYPOINT)
   DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eEffect, oTarget));
else
   DelayCommand(3.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eEffect, GetLocation(oTarget)));

oTarget = GetObjectByTag("EE_BladeClangs");//this sound object plays some neat metal banging sounds
DelayCommand(3.5, SoundObjectPlay(oTarget));

ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 1.0f);
ActionGiveItem(GetItemPossessedBy(OBJECT_SELF, "RodofSevenPartsVIIWee"), oPC);
ActionResumeConversation();

}
