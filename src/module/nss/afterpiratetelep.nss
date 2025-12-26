//Standard script for PCs to continue their waterborne journey
void main()
{

object oPC = GetPCSpeaker();
object oArea = GetArea(oPC);
object oTarget;
location lTarget;

oTarget = GetFirstFactionMember(oPC, FALSE);

while (GetIsObjectValid(oTarget))
   {
    if  (GetArea(oTarget)==oArea)
        {
        lTarget = GetLocalLocation(oTarget, "ShippingDestination");
        AssignCommand(oTarget, ClearAllActions());
        AssignCommand(oTarget, ActionJumpToLocation(lTarget));
        }
   oTarget = GetNextFactionMember(oPC, FALSE);
   }
}

