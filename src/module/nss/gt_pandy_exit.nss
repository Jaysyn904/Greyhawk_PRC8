#include "nw_i0_plot"


void main()
{
    object oPC = GetExitingObject();

    if ( GetIsPlayerCharacter(oPC) )
    {
        //Return Respawn Point to somewhere in GH--say Cuthbert
        //SetLocalInt(oPC, "ResPointInt", 4); // Replaced by:
        // Restore old respawn point.
        SetLocalInt(oPC, "ResPointInt", GetLocalInt(oPC, "GT_Pandy_OldRespawn"));
        DeleteLocalInt(oPC, "GT_Pandy_OldRespawn");
    }

    // Runs our normal OnExit scripts.
    ExecuteScript("anewonexit", OBJECT_SELF);
}
