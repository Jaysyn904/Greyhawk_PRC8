void main()
{

object oPC = GetPCSpeaker();
object oArea = GetArea(oPC);
object oTarget;
location lTarget;
oTarget = GetWaypointByTag("CotDReturn_WP");
lTarget = GetLocation(oTarget);

if (GetAreaFromLocation(lTarget)==OBJECT_INVALID) return;

oTarget=GetFirstFactionMember(oPC, FALSE);

while (GetIsObjectValid(oTarget))
   {
    AssignCommand(oTarget, ClearAllActions());
    if  (GetArea(oTarget)==oArea)
        {
        AssignCommand(oTarget, ClearAllActions());
        AssignCommand(oTarget, ActionJumpToLocation(lTarget));
        }
        oTarget=GetNextFactionMember(oPC, FALSE);
   }
}
