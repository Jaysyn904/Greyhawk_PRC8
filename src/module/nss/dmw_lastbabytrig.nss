void main()
{

object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;
    if (GetItemPossessedBy(oPC, "WoG_CotDBook")== OBJECT_INVALID)
        return;

object oTarget;
object oSpawn;
location lTarget;
oTarget = GetWaypointByTag("WP_Baby");

lTarget = GetLocation(oTarget);
oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_baby3", lTarget);
oTarget = oSpawn;
AssignCommand(oTarget, ActionStartConversation(oPC, ""));

}
