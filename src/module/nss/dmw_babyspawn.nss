//This script spawns Baby's first secret encounter with PC's
//in Mama Esther's

void main()
{
object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;
    if (GetItemPossessedBy(oPC, "DMW_Babyskey")== OBJECT_INVALID)
        return;

    if (GetItemPossessedBy(oPC, "DMW_ThornMedallion")== OBJECT_INVALID)
        return;

object oTarget;
object oSpawn;
location lTarget;
oTarget = GetWaypointByTag("DMW_BabyWP");
lTarget = GetLocation(oTarget);
oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_baby2", lTarget);
oTarget = oSpawn;
AssignCommand(oTarget, ActionStartConversation(oPC, ""));

oTarget = GetWaypointByTag("DMW_babyBox_WP");
lTarget = GetLocation(oTarget);
oSpawn = CreateObject(OBJECT_TYPE_PLACEABLE, "dmw_babysbox", lTarget);

}
