// On death script for dinichtys.
// Frees anyone trapped in the stomach.

void main()
{
    object oStomach = GetObjectByTag("GT_Dinicthys");

    // Tell the stomach to release any captives to this spot.
    SetLocalLocation(oStomach, "DeathLocation", GetLocation(OBJECT_SELF));
    SignalEvent(oStomach, EventUserDefined(200));

    ExecuteScript("nw_c2_default7", OBJECT_SELF);
}
