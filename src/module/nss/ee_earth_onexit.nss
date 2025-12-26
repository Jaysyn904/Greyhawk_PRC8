// OnExit script for the trigger that monitors PCs entering the Temple of
// Elemental Earth Evil, particularly those attempting to leave without
// conducting the required business in the center.


#include "ee_earth_inc"


void main()
{
    // Only fire for PCs.
    object oExiter = GetExitingObject();
    if ( !GetIsPC(oExiter) )
        return;

    // If wearing the special robe, this event is ignored for now.
    if ( GetIsEarthFriend(oExiter) )
    {
        SetLocalInt(oExiter, LV_ROMAJ_EXIT, TRUE);
        return;
    }

    object oSelf = OBJECT_SELF;

    // Elementals patrol!
    event evPatrol = EventUserDefined(EVENT_PATROL);
    int nCount = 0;
    while ( nCount++ < NUM_SENTRIES )
        SignalEvent(GetNearestObjectByTag(EARTH_TAG_BASE + IntToString(nCount), oSelf),
                    evPatrol);
}

