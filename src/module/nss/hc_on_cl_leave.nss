// HCR v3.2.0 -
//::////////////////////////////////////////////////////////////////////////////
//:: FileName:  HC_On_Cl_Leave
//::////////////////////////////////////////////////////////////////////////////
/*

*/
//::////////////////////////////////////////////////////////////////////////////
#include "HC_Drp_On_Leave"
#include "HC_Inc_On_Leave"
//::////////////////////////////////////////////////////////////////////////////


// A small hack to make sure the PC's last area gets an OnExit event.
void EnsureAreaOnExit(object oArea);


void main()
    {
    //define the PC as the object
    object oPC=GetExitingObject();
    //Get the PCs ID
    string sID=GetLocalString(oPC,"sID");

    // Fix for too-long sID's (copied from hc_on_cl_enter by Nocturne)
    sID = GetStringLeft(sID, 30);

    //save the hit points lost
    //int nHitPoints=GetMaxHitPoints(oPC);
    //int nCurrentHP=GetCurrentHitPoints(oPC);
    //nHitPoints=nHitPoints-nCurrentHP;
    //SetCampaignInt("PC_VARS",sID+"LogHP",nHitPoints);
    string pID = GetPlayerID(oPC);
    HCRSetPersistentInt(GetModule(), "SaveHP" + pID, TRUE);
    HCRSetPersistentInt(GetModule(), "LastHP" + pID, GetCurrentHitPoints(oPC));

    object oItem = GetItemPossessedBy(oPC, "gauntletsofthear");
    DestroyObject(oItem);

    object oItem2 = GetItemPossessedBy(oPC, "glovesoftheweapo");
    DestroyObject(oItem2);

    object oItem3 = GetItemPossessedBy(oPC, "HoodofKnowledge");
    DestroyObject(oItem3);

    if (!preEvent())
        return;

    // Remove any PCT's the player may have.
    DrpCrpse();

    // Make sure the PC's last area gets an OnExit event.
    EnsureAreaOnExit(GetLocalObject(oPC, "WoG_Last_Area"));


    postEvent();
}
//::////////////////////////////////////////////////////////////////////////////

// A small hack to make sure the PC's last area gets an OnExit event.
void EnsureAreaOnExit(object oArea)
{
    // Find a spot in the area.
    object oTarget = GetFirstObjectInArea(oArea);
    if ( oTarget == OBJECT_INVALID )
        // If this happens, there is nothing to clean up.
        return;

    // Force an OnExit event. ("tk_listener" is an undetectable creature.)
    object oTriggerer = CreateObject(OBJECT_TYPE_CREATURE, "tk_listener", GetLocation(oTarget), FALSE, "FAKE_EXIT_TRIGGERER");
    AssignCommand(oTriggerer, JumpToLocation(GetStartingLocation()));

    // Cleanup.
    DestroyObject(oTriggerer, 30.0); // Possibly excessive, but we do want the jump to happen.
}

