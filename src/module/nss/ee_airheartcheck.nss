//::///////////////////////////////////////////////
//:: FileName ee_airheartcheck
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 7/23/2010 10:11:13 PM
//:://////////////////////////////////////////////
#include "nw_i0_tool"

int StartingConditional()
{

    // Make sure the PC speaker has these items in their inventory
    if(!HasItem(GetPCSpeaker(), "EE_WaterSacrifice"))
        return FALSE;

    return TRUE;
}
