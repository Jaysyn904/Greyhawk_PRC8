
void main()
{

object oPC = GetLastUsedBy();

if (!GetIsPC(oPC)) return;

object oTarget;
oTarget = GetObjectByTag("VoH_DungeonExit");

AssignCommand(oTarget, ActionOpenDoor(oTarget));

FloatingTextStringOnCreature("You can hear a faint click and boom in the distance, as if a door just opened.", oPC);

}
