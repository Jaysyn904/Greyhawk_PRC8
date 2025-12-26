// Put this under "Actions Taken" in the conversation editor.
//This is for the Scarlet Brotherhood ambush when a PC is discovered

#include "nw_i0_generic"
#include "x0_i0_partywide"


void main()
{
    object oSpawn;
    effect eVFX;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Make us dislike the PC's party more.
    //AdjustReputationWithFaction(oPC, OBJECT_SELF, -100);

    // Attack the PC.
    //AdjustReputation(oPC, OBJECT_SELF, -100);
    SetIsTemporaryEnemy(oPC);
    DetermineCombatRound(oPC);
    AssignCommand(OBJECT_SELF, ActionAttack(oPC));

    // Have us say something.
    SpeakString("Imposters!  Kill them!  Kill them all!");

    // Spawn some ninjas.

    eVFX = EffectVisualEffect(471);
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_ninjasquad", GetLocation(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_ninjasquad", GetLocation(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_ninjasquad", GetLocation(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_ninjasquad", GetLocation(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));
}

