// HCR v3.2.0 -
//::////////////////////////////////////////////////////////////////////////////
//:: FileName:  HC_On_Ply_Lvl_Up
//::////////////////////////////////////////////////////////////////////////////
/*

*/
//::////////////////////////////////////////////////////////////////////////////
//#include "HC_Inc"       // Used for HCR's level trainer
//#include "HC_Text_Lvl"  // Used for HCR's level trainer
#include "tk_hips_inc"
#include "deity_onlevel"
#include "tk_rdd_include"
//::////////////////////////////////////////////////////////////////////////////



// Delevels a PC then restores xp.
void ResetLevel(object oPC);
void ResetLevel(object oPC)
{
    int iXP = GetXP(oPC);           // XP to restore to.
    int iLevel = GetHitDice(oPC);   // Level to drop below.
    int iXPLastLevel = iLevel * (iLevel-1) * 500 - 1;  // XP for current level minus 1.

    // Remove the most recent leveling, and restore it.
    SetXP(oPC, iXPLastLevel);
    DelayCommand(0.5, SetXP(oPC, iXP)); // Delayed so the GUI reacts properly.
}


void main()
{
    object oPC  = GetPCLevellingUp();

    // HCR's level trainer support, slightly tweaked. (Not used on WoG)
    // (Could be adjusted into tithing requirements if that is ever desired.)
    //if ( GetLocalInt(GetModule(), "LEVELTRAINER") )
    //    if ( !HCRGetPersistentInt(oPC, "ALLOWLEVEL") )
    //    {
    //        // Did not pay for training.
    //        FloatingTextStringOnCreature(GAINLEVEL, oPC, FALSE);
    //        ResetLevel(oPC);
    //        return;
    //    }


    // These statements control allowing clerics to level based on the pantheon.
    if ( GetLocalInt(GetModule(), "Deity_Required") )  // Turn cleric deity requirements off with this switch.
        if ( !CheckDeityRestrictions(oPC) )
        {
            // Player already got feedback. just reject the level at this point.
            ResetLevel(oPC);
            return;
        }

    // At this point, the level was accepted. Update the bookkeeping.
    DeityRestrictionsPostLevel(oPC);    // Tracking clerical advancement.
    TK_HiPS_OnFeatChange(oPC);          // HiPS restrictions.
    RDD_OnLevel(oPC);//RDD variant approvals
    //HCRDeletePersistentInt(oPC, "ALLOWLEVEL");    // HCR's level trainer.
}

