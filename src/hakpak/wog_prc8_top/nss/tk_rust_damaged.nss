//:://////////////////////////////////////////////////
//:: tk_rust_damaged
/*
  OnDamaged event handler for rust monsters.

  This will allow the rust monster to cease pursuit
  of those without metal if the mosnter has not been
  damaged in a while.
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////

#include "tk_rust_inc"

void main()
{
    object oSelf = OBJECT_SELF;
    int nDamage = GetTotalDamageDealt();

    // Track this -- we need to fight!
    SetLocalInt(oSelf, LV_RUST_DAMAGED,  GetLocalInt(oSelf, LV_RUST_DAMAGED) + nDamage);
    // Forget about it after a while.
    DelayCommand(18.0, SetLocalInt(oSelf, LV_RUST_DAMAGED,
                            GetLocalInt(oSelf, LV_RUST_DAMAGED) - nDamage));

    // Fall down to default handling.
    ExecuteScript("nw_c2_default6", oSelf);
}

