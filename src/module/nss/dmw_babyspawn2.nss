// dmw_babyspawn2.nss
// OnEnter event handler for trigger in area
// "GH - The Green Dragon Inn Second Floor" (resref: area071)
// This allows Baby to spawn if the PC's party has the talisman
// and Baby isn't already there.
#include "x0_i0_partywide"
void main()
{
    object oTarget;
    object oSpawn;
    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();
    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;
    // Don't spawn if Baby is already here
    oSpawn = GetNearestObjectByTag("DMW_Baby3", oPC);
    if ( GetIsObjectValid(oSpawn) )
        return;
    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_BABY__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_BABY__" + GetTag(OBJECT_SELF), TRUE);
    // If the PC's party has the item "DMW_DraconicTalisman".
    if ( GetIsItemPossessedByParty(oPC, "DMW_DraconicTalisman") )
    {
        // Spawn Baby.
        oTarget = GetWaypointByTag("DMW_BabyWP3");
        oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_baby3", GetLocation(oTarget));
    }
    else
    {  //nothing happens
    }
}
