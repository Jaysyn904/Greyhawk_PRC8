
//Put this OnEnter
void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

object oTarget;
oTarget = GetObjectByTag("ZEP_DOGDOBERPUP");

AdjustReputation(oPC, oTarget, 20);

oTarget = GetObjectByTag("GreyhawkGuard");

AdjustReputation(oPC, oTarget, 20);

oTarget = GetObjectByTag("Brander");

AdjustReputation(oPC, oTarget, 20);

}

