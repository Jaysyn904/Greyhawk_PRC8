void main()
{

object oPC = GetPCSpeaker();

object oTarget = GetWaypointByTag("WP_PitReturn");

location lTarget = GetLocation(oTarget);

if (GetAreaFromLocation(lTarget)==OBJECT_INVALID) return;

AssignCommand(oPC, ClearAllActions());

DelayCommand(1.5, AssignCommand(oPC, ActionJumpToLocation(lTarget)));

}

