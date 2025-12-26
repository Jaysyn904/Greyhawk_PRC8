// Tag-based script for the grappling hook item.
// This will combine the hook and the target rope item to create a grappling rope.
// Non-standard ropes are acepted if they have a local string named
// "ROPE_GRAPPLING_RESREF" that contains the ResRef of the grappling item to create.

#include "x2_inc_switches"
#include "crp_inc_rope"

void main()
{
    // This event was processed.
    SetExecutedScriptReturnValue();
    // We're only handling item activation.
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE )
        return;

    object oRope = GetItemActivatedTarget();
    object oHook = GetItemActivated();
    object oActivator = GetItemActivator();
    object oNewRope = OBJECT_INVALID;

    // Make sure the target is an item.
    if ( GetObjectType(oRope) == OBJECT_TYPE_ITEM )
        // Attach the hook to the rope.
        // (This will fail if oRope is not a valid rope.)
        oNewRope = AttachHook(oRope, oHook, oActivator);

    if ( oNewRope == OBJECT_INVALID )
        // Invalid target, apparently.
        FloatingTextStrRefOnCreature(83384, oActivator, FALSE); // * Failure - Invalid Target *
}

