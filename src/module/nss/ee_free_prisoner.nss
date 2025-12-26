#include "nw_i0_tool"
void main()
{
    RewardPartyXP(100, GetPCSpeaker(), TRUE);

    // Prisoner flees.
    object oPrisonExit = GetObjectByTag("EE_PrisonerExit");
    ActionMoveToObject(oPrisonExit, TRUE, 15.0);
    ActionDoCommand(DestroyObject(OBJECT_SELF));
    SetCommandable(FALSE); // Among other things, prevents the convo from repeating.

    // Backup destruction
    DestroyObject(OBJECT_SELF, 12.0);
}
