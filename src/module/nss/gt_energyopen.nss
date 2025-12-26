void main()
{

object oPC = GetLastUsedBy();

if (!GetIsPC(oPC)) return;

object oTarget;
oTarget = GetObjectByTag("GT_EnergyDoor");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

oTarget = GetObjectByTag("LightingPillar");

SoundObjectStop(oTarget);

SoundObjectSetVolume(oTarget, 0);

}
