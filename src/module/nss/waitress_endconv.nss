// Used when an interactive waitress' conversation ends.
// Causes waitress to resume whatever activity is appropriate.

#include "nw_i0_generic"
#include "waitress_inc"

void main()
{
    object oChair;

    // Figure out what we were doing.
    switch ( GetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS) )
    {
        case WAITRESS_STATUS_DEFAULT:
                // Wander around until the next heartbeat.
                PlayMobileAmbientAnimations();
                break;

        case WAITRESS_STATUS_ENROUTE:
                // Resume walking to customer.
                oChair = GetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET);
                ActionMoveToObject(oChair, FALSE, 3.0);
                ActionDoCommand(TakeOrder(oChair));
                break;

        case WAITRESS_STATUS_ONBREAK:
                // Waitress can "look lively", but must not start either a
                // "move to point" or a "wait" action. This way the heartbeat
                // will resume the break actions.
                ActionRandomWalk();
                break;

        case WAITRESS_STATUS_GETDRINKS:   // Getting drinks. (Not implemented yet.)
        case WAITRESS_STATUS_SERVEDRINKS: // Delivering drinks.  (Not implemented yet.)
        default: // Unknown; reset to default.
                SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
                // Wander around until the next heartbeat.
                PlayMobileAmbientAnimations();
    }

}

