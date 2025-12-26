#include "nw_i0_generic"
#include "x0_i0_partywide"

void main()
{

// Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

object oTarget;
oTarget = OBJECT_SELF;

ActionCastSpellAtObject(SPELL_SHADOW_SHIELD, oTarget, METAMAGIC_ANY, TRUE, 15, PROJECTILE_PATH_TYPE_DEFAULT, TRUE);
ActionCastSpellAtObject(SPELL_DIVINE_POWER, oTarget, METAMAGIC_ANY, TRUE, 15, PROJECTILE_PATH_TYPE_DEFAULT, TRUE);

// Make us dislike the PC's party more.
AdjustReputationWithFaction(oPC, OBJECT_SELF, -100);

// Attack the PC.
SetIsTemporaryEnemy(oPC);
DetermineCombatRound(oPC);
}

