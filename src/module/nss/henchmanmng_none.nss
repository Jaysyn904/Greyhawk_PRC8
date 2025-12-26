//::///////////////////////////////////////////////
//:: FileName henchmanmng_none
//:://////////////////////////////////////////////
//:: This script will cause the henchman to give the PC a bag of holding.
//:: The PC will add possessions to it,
//:: and then use dialog to give the bag back to the
//:: henchman.
//:://////////////////////////////////////////////
//:: Created By: Pausanias
//:://////////////////////////////////////////////

#include "henchbagtype"

void main()
{
    // This variable is checked for in dialogue. HenchmanInv = 1
    // means that the PC has the Henchman's inventory.
    SetLocalInt(OBJECT_SELF, "HenchmanInv", 1);

    // Give the PC a bag of holding or other container.
    CreateInventoryBag(GetPCSpeaker());
}

