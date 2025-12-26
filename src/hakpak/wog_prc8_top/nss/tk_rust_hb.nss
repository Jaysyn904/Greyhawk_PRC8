//:://////////////////////////////////////////////////
//:: tk_rust_hb
/*
  Default OnHeartbeat script for rust monsters.

  This script causes rust monsters to go scavanging
  for metal.

  Supports the standard waypoint walking (if no metal
  is found) and user-defined event throwing, but does
  not support other flags (e.g. immobile animations)
  as they do not "fit" rust monsters well (and I want
  to keep overhead down).
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////


#include "tk_rust_inc"


void main()
{
    object oSelf = OBJECT_SELF;

    // If runnning very low AI (a.k.a. no PCs in the area) then abort (for performance).
    if ( GetAILevel(oSelf) == AI_LEVEL_VERY_LOW )
        return;

    // Avoid interrupting more important stuff like conversation.
    // (Combat is checked inside HuntMetal().)
    if ( !IsInConversation(oSelf) )
        // Hunt for metal.
        HuntMetal(TRUE);

    // Send the user-defined event signal, if it was requested.
    if ( GetSpawnInCondition(NW_FLAG_HEARTBEAT_EVENT) )
        SignalEvent(oSelf, EventUserDefined(EVENT_HEARTBEAT));
}

