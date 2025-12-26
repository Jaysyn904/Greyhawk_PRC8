//::///////////////////////////////////////////////
//:: FileName oldcitykeys
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 12/29/03 11:47:01 AM
//:://////////////////////////////////////////////
void main()
{
    object oPC = GetEnteringObject();

    // Only need to check PCs (and associates)
    if ( !GetIsPC(oPC)  &&  !GetIsPC(GetMaster(oPC)) )
        return;

    // Remove assundry inn keys.
    DestroyObject(GetItemPossessedBy(oPC, "BlackOrchidKey"));
    DestroyObject(GetItemPossessedBy(oPC, "BrassDragonInnKey"));
    DestroyObject(GetItemPossessedBy(oPC, "GoldDiggerTavernKey"));
    DestroyObject(GetItemPossessedBy(oPC, "GreenDragonInnKey"));
    DestroyObject(GetItemPossessedBy(oPC, "HangedManInnKey"));
    DestroyObject(GetItemPossessedBy(oPC, "MadameZaccarusosRoomKey"));
    DestroyObject(GetItemPossessedBy(oPC, "MamaEsthersRoomKey"));
    DestroyObject(GetItemPossessedBy(oPC, "SteelArrowKey"));
    DestroyObject(GetItemPossessedBy(oPC, "CritInnKey"));

    // Make sure the waitresses and guards do not hate each other.
    object oFaction1Member = GetObjectByTag("NW_WAITRESS");
    object oFaction2Member = GetObjectByTag("GreyhawkGuard");
    AdjustReputation(oFaction1Member, oFaction2Member, 50);
    AdjustReputation(oFaction2Member, oFaction1Member, 50);
}
