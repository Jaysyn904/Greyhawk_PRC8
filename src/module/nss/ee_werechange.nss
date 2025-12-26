//Transforms buxom heavenly angels into ravenous werewolves.//
//There are two such creatures; the goal is to turn each into a raving werewolf//
//under a certain condition to be defined in a conversation.  This script//
//checks a local integer to make sure Angels have not already changed,//
// then makes the change, to include, body, name, and portrait, removes//
//plot flag, and then sets faction to hostile and determine combat round.//
//Simulataneously, because it is possible for PC's not to trigger this encounter,//
//the original werewolves must be destroyed from the secret location if they//
//make this transformation.//

#include "hench_i0_ai"

void main()
{

    object oPC = GetLastDisturbed();
    if (!GetIsPC(oPC)) return;
    int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
    if (DoOnce==TRUE) return;
    SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    object oTarget;
    effect eShape = SupernaturalEffect(EffectPolymorph(POLYMORPH_TYPE_WEREWOLF));
    effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);

    // Only transform once.
    oTarget = GetObjectByTag("EE_FakeAngel1");
    if ( GetLocalInt(oTarget, "WEREWOLFCHANGE") )
        return;
    SetLocalInt(oTarget, "WEREWOLFCHANGE", TRUE);
    SetPortraitResRef(oTarget, "po_werewolf_");
    SetName(oTarget, "Ravenous Werewolf");
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eShape, oTarget);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetLocation(oTarget));
    SetPlotFlag(oTarget, FALSE);

    // Turns into an enemy.
    DelayCommand(1.0, SetIsTemporaryEnemy(oPC, oTarget));
    DelayCommand(1.1, AssignCommand(oTarget, ActionAttack(oPC)));
    DelayCommand(1.2, AssignCommand(oTarget, DetermineCombatRound(oPC)));

    // Only transform once.
    oTarget = GetObjectByTag("EE_FakeAngel2");
    if ( GetLocalInt(oTarget, "WEREWOLFCHANGE") )
        return;
    SetLocalInt(oTarget, "WEREWOLFCHANGE", TRUE);
    SetPortraitResRef(oTarget, "po_werewolf_");
    SetName(oTarget, "Ravenous Werewolf");
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eShape, oTarget);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetLocation(oTarget));
    SetPlotFlag(oTarget, FALSE);

    // Turns into an enemy.
    DelayCommand(1.0, SetIsTemporaryEnemy(oPC, oTarget));
    DelayCommand(1.1, AssignCommand(oTarget, ActionAttack(oPC)));
    DelayCommand(1.2, AssignCommand(oTarget, DetermineCombatRound(oPC)));

    //Destroys former werewolf copies in other room
    oTarget = GetObjectByTag("EE_Werewolf1");
    DestroyObject(oTarget, 0.8);
    oTarget = GetObjectByTag("EE_Werewolf2");
    DestroyObject(oTarget, 0.8);

}
