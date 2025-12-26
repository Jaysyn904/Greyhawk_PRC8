// Tag-based script for a Rope of Climbing.
// This will either throw the rope up at something to climb to (an object with
// the tag "PIT_EDGE") or lower the rope down into a pit (an object with the
// tag "PIT").
//
// This is based on the C.R.A.P. script crpi_graprope and demonstrates one way
// to create your own ropes.


#include "x2_inc_switches"
#include "crp_inc_rope"


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget);
// Animations and the creation of the rope placeables for an "up" transition.
void AnimateThrowRope(object oRope, object oTarget);


void main()
{
    // This event was processed.
    SetExecutedScriptReturnValue();
    // We're only handling item activation.
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE )
        return;

    location lTarget = GetItemActivatedTargetLocation();
    object oRope = GetItemActivated();
    object oActivator = GetItemActivator();

    // Find the real target.
    object oTarget = GetNearestGrapplingTarget(lTarget, oActivator);
    string sTag = GetTag(oTarget);

    if ( sTag == "PIT" )
        // Lower the rope.
        AssignCommand(oActivator, AnimateLowerRope(oRope, oTarget));
    else if ( sTag == "PIT_EDGE" )
        // Throw the rope.
        AssignCommand(oActivator, AnimateThrowRope(oRope, oTarget));
    else
        // No valid target found.
        FloatingTextStringOnCreature("You see no valid targets within range.",
                                     oActivator, FALSE);
}


// -----------------------------------------------------------------------------


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget)
{
    ClearAllActions();
    ActionMoveToObject(oTarget, FALSE, 2.0);
    ActionDoCommand(SetFacingPoint(GetPosition(oTarget)));
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.0);
    ActionDoCommand(SendMessageToPC(OBJECT_SELF,
        "Your " + GetName(oRope) + ", with a mind of its own, secures " +
        "itself, then snakes down into the " + GetName(oTarget) + "."));
    ActionDoCommand(LowerRope(oRope, oTarget));
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.0);
}


// Animations and the creation of the rope placeables for an "up" transition.
void AnimateThrowRope(object oRope, object oTarget)
{
    // Get ready to throw.
    ClearAllActions();
    ActionMoveToObject(oTarget, FALSE, 3.0);
    ActionDoCommand(SetFacingPoint(GetPosition(oTarget)));
    ActionWait(0.5);
    // Throwing.
    ActionDoCommand(SendMessageToPC(OBJECT_SELF,
            "Your " + GetName(oRope) + ", with a mind of its own, snakes " +
            "upward through the darkness towards the " + GetName(oTarget) + "."));
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1);
    // Results.
    ActionWait(0.5);
    ActionDoCommand(RaiseRope(oRope, oTarget, "crpp_ropebundle"));
}

