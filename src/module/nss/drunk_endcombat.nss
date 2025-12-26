// This script is for the drunk's OnCombatRoundEnd event.

#include "prc_inc_util"

void main()
{
    ExecuteScript("nw_c2_default3", OBJECT_SELF);
    ClearPersonalReputation( GetLastHostileActor());
    ClearPersonalReputation( GetLastDamager());
    ClearPersonalReputation( GetLastAttacker());
    PRCForceRest( OBJECT_SELF);
    SetLocalString( OBJECT_SELF, "Activity", "Idle");
}

