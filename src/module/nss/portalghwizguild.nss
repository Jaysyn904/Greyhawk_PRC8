void main()
{
object oPC = GetLastUsedBy();
//delcares who last clicked it.
object oWpoint;

oWpoint = GetObjectByTag("WP_GHMageGuildPort");
//declares the waypoint's tag, that you will port to.

AssignCommand(oPC,ClearAllActions());
//clears everything to teleport.

DelayCommand(0.2,AssignCommand(oPC,ActionJumpToObject(oWpoint)));
//ports to the object waypoint.

DestroyObject(OBJECT_SELF,0.9f);

}
