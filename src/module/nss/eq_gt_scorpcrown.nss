void main()
{

object oPC = GetPCItemLastEquippedBy();

object oItem;
oItem = GetPCItemLastEquipped();

if (!GetIsPC(oPC)) return;

if (GetLocalInt(oPC, "eq_"+GetTag(oItem))) return;

SetLocalInt(oPC, "eq_"+GetTag(oItem), TRUE);

object oTarget;
oTarget = oPC;

effect eEffect;
eEffect = EffectKnockdown();

eEffect = SupernaturalEffect(eEffect);

ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oTarget, 10.0f);

DelayCommand(1.0, FloatingTextStringOnCreature("You feel cold...very very cold.... the room is spinning.... your clothes feel tight, constricting...", oPC));

DelayCommand(2.0, SetCreatureAppearanceType(oTarget, APPEARANCE_TYPE_STINGER_CHIEFTAIN));

DelayCommand(2.0, SetPortraitResRef(oTarget, "po_giascorpa_"));

}

