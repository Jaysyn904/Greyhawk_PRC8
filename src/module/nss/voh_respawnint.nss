#include "nw_i0_plot"

void main()
{
    object oPC = GetEnteringObject();

    // Only need to respond to player characters.
    if ( !GetIsPlayerCharacter(oPC) )
        return;

    // Set the respawn point to be Hommlet's temple.
    SetLocalInt(oPC, "ResPointInt", 7);
    // WoG standard area OnEnter script.
    ExecuteScript("anewonenter", OBJECT_SELF);
}
