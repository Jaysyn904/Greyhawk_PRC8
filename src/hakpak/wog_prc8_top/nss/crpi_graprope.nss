// Tag-based script for the grappling rope item.
// This will either throw the rope up at something to climb to (an object with
// the tag "PIT_EDGE") or lower the rope down into a pit (an object with the
// tag "PIT").
//
// This also supports breaking a grappling rope into its component pieces, if
// the module allows the unique power to target the item itself (instead of
// being "self-only", which targets the PC).


#include "x2_inc_switches"
#include "crp_inc_rope"


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget);
// Animations and the creation of the rope placeables for an "up" transition.
// Involves a throw check.
void AnimateThrowRope(object oRope, object oTarget);


void main()
{
    // This event was processed.
    SetExecutedScriptReturnValue();
    // We're only handling item activation.
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE )
        return;

    location lTarget = GetItemActivatedTargetLocation();
    object oTarget = GetItemActivatedTarget();
    object oRope = GetItemActivated();
    object oActivator = GetItemActivator();

    // Check for an attempt to untie the hook.
    if ( oTarget == oRope )
        DetachHook(oRope, oActivator);

    else
    {
        // Find the real target.
        object oRealTarget = GetNearestGrapplingTarget(lTarget, oActivator);
        string sTag = GetTag(oRealTarget);

        if ( sTag == "PIT" )
            // Lower the rope.
            AssignCommand(oActivator, AnimateLowerRope(oRope, oRealTarget));
        else if ( sTag == "PIT_EDGE" )
            // Throw the rope.
            AssignCommand(oActivator, AnimateThrowRope(oRope, oRealTarget));
        else
            // No valid target found.
            FloatingTextStringOnCreature("You see no valid targets within range.",
                                         oActivator, FALSE);
    }
}


// -----------------------------------------------------------------------------


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget)
{
    ClearAllActions();
    ActionMoveToObject(oTarget, FALSE, 2.0);
    ActionDoCommand(SetFacingPoint(GetPosition(oTarget)));
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.0);
    ActionDoCommand(LowerRope(oRope, oTarget, "crpp_graphook"));
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.0);
}


// Does the throw check, sends a feedback message, and, if successful, creates
// the "up" rope transtition.
void DoThrowResult(object oRope, object oTarget)
{
    // Check the success of the throw.
    if ( RopeThrowCheck(oRope, oTarget) )
    {
        // Success!
        FloatingTextStringOnCreature("The grappling hook catches.", OBJECT_SELF, FALSE);
        RaiseRope(oRope, oTarget);
    }
    else
        // Failure :(
        FloatingTextStringOnCreature("Your throw is off. The hook does not catch.", OBJECT_SELF, FALSE);
}


// Animations and the creation of the rope placeables for an "up" transition.
// Involves a throw check.
void AnimateThrowRope(object oRope, object oTarget)
{
    // Create a visual effect targeting something high above oTarget.
    location lTarget = GetLocation(oTarget);
    location lHighTarget =
        Location(GetAreaFromLocation(lTarget),
                 GetPositionFromLocation(lTarget) + Vector(0.0, 0.0, 10.0),
                 GetFacingFromLocation(lTarget));
    object oHighTarget = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_bomb", lHighTarget);
    effect eThrow = EffectVisualEffect(359); // Dart -- somewhat close to a grappling hook?

    // Get ready to throw.
    ClearAllActions();
    ActionMoveToObject(oTarget, FALSE, 3.0);
    ActionDoCommand(SetFacingPoint(GetPosition(oTarget)));
    ActionWait(0.5);
    // Throwing.
    ActionDoCommand(SendMessageToPC(OBJECT_SELF,
        "You throw your grappling hook at the " + GetName(oTarget) + "."));
    ActionDoCommand(DelayCommand(0.7,
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eThrow, oHighTarget)));
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1);
    // Results.
    ActionWait(0.5);
    ActionDoCommand(DoThrowResult(oRope, oTarget));

    // Make sure the temp object gets destroyed, even if the above actions are
    // interrupted, but still give reasonably enough time for the visual effect.
    DestroyObject(oHighTarget, 30.0);
}

