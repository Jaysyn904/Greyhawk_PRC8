//:://////////////////////////////////////////////////
//:: tk_convo_udonly, trimmed from NW_C2_DEFAULT4
/*
  OnConversation event handler that does nothing
  but send the user-defined event. (It ignores
  shouts and attempts to start a conversation.)
 */
//:://////////////////////////////////////////////////

#include "x0_i0_spawncond"

void main()
{
    // If petrified, jump out.
    if ( GetHasEffect(EFFECT_TYPE_PETRIFY, OBJECT_SELF) )
        return;

    // If dead, exit directly.
    if ( GetIsDead(OBJECT_SELF) )
        return;

    // Send the user-defined event if appropriate.
    if ( GetSpawnInCondition(NW_FLAG_ON_DIALOGUE_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_DIALOGUE));
}

