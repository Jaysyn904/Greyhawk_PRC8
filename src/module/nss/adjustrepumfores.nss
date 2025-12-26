
//Put this OnEnter
void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

object oTarget;
oTarget = GetObjectByTag("NW_RAVEN");

AdjustReputation(oPC, oTarget, 50);

oTarget = GetObjectByTag("NW_RAPTOR001");

AdjustReputation(oPC, oTarget, 50);

}

