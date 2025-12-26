//  ----------------------------------------------------------------------------
//  prc_pwondeath
//  ----------------------------------------------------------------------------
/*
    PRC sidecar OnDeath Creature Event Script

    Added respawn code if you want a monster to respawn put RESPAWN in its TAG
    name. If you want it to respawn at a certain point add a waypoint with same
    TAG name as monster. If you want to use random spawn points add waypoints with
    same TAG name as monster + 1 to 10. Respawn timer can be changed if desired.

    If you want monsters to respawn with different delays use multiple scripts.
*/
//  ----------------------------------------------------------------------------
/*
    HCR 3.02 - 09 Oct 2004 - Sunjammer
    - quick and dirty patch for 1.64 (removed 0xp hack)
    - note this file is currently being rewitten for 3.02

    Credits:
    - Preston Watamaniuk
*/
//  ----------------------------------------------------------------------------
#include "hc_inc"
#include "hc_inc_exp"
#include "hc_inc_npccorpse"
#include "x0_i0_spawncond"
#include "x2_inc_compon"
#include "x0_i0_stringlib"

//  ----------------------------------------------------------------------------
//  PROTOTYPES
//  ----------------------------------------------------------------------------

void HC_ClearInventory();
void HC_RespawnObject(int nType, string sResRef, location lLoc, float fFacing, string sNewTag);
void HC_DoCreatureRespawn();


//  ----------------------------------------------------------------------------
//  FUNCTIONS
//  ----------------------------------------------------------------------------

void HC_ClearInventory()
{
    // Destroy all equipped slots.
    object oItem;
    int nSlot;
    for (nSlot = 0; nSlot < NUM_INVENTORY_SLOTS; nSlot++)
    {
        oItem = GetItemInSlot(nSlot);
        if (GetIsObjectValid(oItem) && !GetDroppableFlag(oItem))
            DestroyObject(oItem);
    }

    // Destroy all inventory items.
    oItem = GetFirstItemInInventory();
    while (GetIsObjectValid(oItem))
    {
        if (!GetDroppableFlag(oItem))
            DestroyObject(oItem);

        oItem = GetNextItemInInventory();
    }
}


void HC_RespawnObject(int nType, string sResRef, location lLoc, float fFacing, string sNewTag)
{
  object oRespawn = CreateObject(nType, sResRef, lLoc);
  object oNew = CopyObject(oRespawn, lLoc, OBJECT_INVALID, sNewTag);
  DestroyObject(oRespawn);
  AssignCommand(oNew, ActionDoCommand(SetFacing(fFacing)));
}


void HC_DoCreatureRespawn()
{
  object oSelf = OBJECT_SELF;
  location lLoc;
  float fFacing;
  int nType = GetObjectType(oSelf);
  string sRef = GetResRef(oSelf);
  string sTag = GetTag(oSelf);
  string sRan = IntToString(d10(1));
  object oWaypoint = GetWaypointByTag(sTag + sRan);
  if (GetIsObjectValid(oWaypoint))
    {
     lLoc = GetLocation(oWaypoint);
     fFacing = GetFacing(oWaypoint);
    }
  else
    {
     oWaypoint = GetWaypointByTag(sTag);
     if (GetIsObjectValid(oWaypoint))
       {
        lLoc = GetLocation(oWaypoint);
        fFacing = GetFacing(oWaypoint);
       }
     else
       {
        lLoc = GetLocalLocation(oSelf, "spawn");
        if (GetIsObjectValid(GetAreaFromLocation(lLoc)))
          DeleteLocalInt(oSelf, "spawn");
        else
          lLoc = GetLocation(oSelf);
        fFacing = GetFacing(oSelf);
       }
    }

  // The following is a random time to respawn, to use uncomment line below and comment the second line.
  //float fDelay = IntToFloat(d100(3) + 60);
  float fDelay = 600.0;// 300.0 = 5 minute delay. Adjust as desired.
  AssignCommand(GetModule(), DelayCommand(fDelay, HC_RespawnObject(nType, sRef, lLoc, fFacing, sTag)));
}


//  ----------------------------------------------------------------------------
//  MAIN
//  ----------------------------------------------------------------------------

void main()
{
    object oSelf = OBJECT_SELF;

    // Fix for NWN bug w/ NPC's that are not dead calling this script.
    if ( GetLocalInt(oSelf, "DEAD") )
    {
        DeleteLocalInt(oSelf, "DEAD");
        return;
    }
    SetLocalInt(oSelf, "DEAD", TRUE);

    object oKiller = GetLastKiller();

    // pre-emptive abort: creature killed itself
    if ( oKiller == oSelf )
        return;


    // drop a custom item or items (separated by spaces) if needed
    string sDeathItemRRList = GetLocalString(oSelf, "DROP_ON_DEATH_RESREFS");
    string sDeathItemRR;
    int nItemNum;
    // object oPC;
    // oPC = oKiller;
    // if (!GetIsPC(oPC))
        // oPC = GetFirstPC();
    if ( sDeathItemRRList != "" )
        {
        //SendMessageToPC(oPC, "
        int nNumItems = GetNumberTokens(sDeathItemRRList, " ");

        for (nItemNum = 0; nItemNum < nNumItems; nItemNum++)
            {
            sDeathItemRR = GetTokenByPosition(sDeathItemRRList, " ", nItemNum);
            CreateItemOnObject(sDeathItemRR, oSelf);
            }
        }

    // Respawn this creature if it is tagged for it.
    if ( FindSubString(GetTag(oSelf), "RESPAWN") > -1 )
        HC_DoCreatureRespawn();

    // Create NPC corpse or clear out inventory.
    if (GetLocalInt(GetModule(), "NPCCORPSE"))
        HC_NPCCorpse_CreateCorpse(oSelf);
    else
        HC_ClearInventory();

    // Award (custom) XP.
    if ( !GetLocalInt(oSelf, "KillXP_DoOnce") )  // Guard against raise/rez exploit.
    {
        AwardKillXP(oKiller);
        SetLocalInt(oSelf, "KillXP_DoOnce", TRUE);
    }
}


