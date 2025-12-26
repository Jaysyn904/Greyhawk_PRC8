#include "nw_i0_plot"


void main()
{
    object oPC = GetEnteringObject();

    // Since we are setting local variables, be careful to exclude DMS, which
    // avoids some unneeded overhead for the server.
    if ( GetIsPlayerCharacter(oPC) )
    {
        // Record old respawn point.
        int nRespawn = GetLocalInt(oPC, "ResPointInt");
        if ( nRespawn != 9 )
            SetLocalInt(oPC, "GT_Pandy_OldRespawn", nRespawn);
        // Attaches silver cord to player; if he dies he will return to the Sextant.
        SetLocalInt(oPC, "ResPointInt", 9);

        // WoG standard area OnEnter script.
        ExecuteScript( "anewonenter", OBJECT_SELF);
    }
}
