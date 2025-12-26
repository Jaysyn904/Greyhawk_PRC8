void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

if (GetItemPossessedBy(oPC, "GT_UrnstSeal")== OBJECT_INVALID)
   return;

object oTarget;
oTarget = GetObjectByTag("GT_DukeDoors");

SetLocked(oTarget, FALSE);

AssignCommand(oTarget, ActionOpenDoor(oTarget));

}
