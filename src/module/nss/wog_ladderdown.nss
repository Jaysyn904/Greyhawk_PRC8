//Script to take PCs off ship

void main()
{

object oPC = GetPCSpeaker();
object oTarget;
location lTarget;
oTarget = GetWaypointByTag("WoG_OffShip");

lTarget = GetLocation(oTarget);
    if (GetAreaFromLocation(lTarget)==OBJECT_INVALID) return;
    SetLocalLocation(oPC, "ls_stored_loc", GetLocation(oPC));
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionJumpToLocation(lTarget));

}
