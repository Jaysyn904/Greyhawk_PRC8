// OnExit handler for the area with Zuggtmoy (ToEE Level 3).
// (Assumes the caller is an area, but only because it executes "anewonexit".)


#include "ee_zugg_inc"


void main()
{
    // Only fire for PCs.
    if ( !GetIsPC(GetExitingObject()) )
        return;

    // Was that the last living PC that left?
    object oPC = GetFirstObjectInArea();
    if ( !GetIsPC(oPC)  ||  GetIsDead(oPC) )
        oPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, oPC, 1,
                                 CREATURE_TYPE_IS_ALIVE, TRUE);
    if ( oPC == OBJECT_INVALID )
    {
        // All surviving PCs have left. Despawn Zuggtmoy (if still alive and kicking).
        object oZuggtmoy = GetObjectByTag(TAG_ZUGGTMOY);
        if ( oZuggtmoy != OBJECT_INVALID  &&  !GetIsDead(oZuggtmoy)  &&
             !GetLocalInt(oZuggtmoy, LV_END_SEQUENCE) )
        {
            // Reset the Zuggtmoy encounter.
            DestroyObject(oZuggtmoy);
            SetEncounterActive(TRUE, GetObjectByTag(TAG_ZUGGTMOY_ENCOUNTER));
        }
    }

    // Daisy chain to the next cleanup script to handle the other creatures.
    // (Must be outside the above "if" because it needs to run for all PCs, not
    // just the last one.)
    ExecuteScript("_ss_area_exit", OBJECT_SELF);
}

