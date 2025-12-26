// Tag-based script for the rope item.
// This will lower the rope down into a pit (an object with the tag "PIT").
//
// This also supports tying on a grappling hook, if the module allows the
// unique power to target another item (i.e. not "self-only").


#include "x2_inc_switches"
#include "x3_inc_horse"
#include "crp_inc_rope"


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget, object oMallet, object oSpikes);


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

    // Check for an attempt to tie on a hook.
    if ( GetObjectType(oTarget) == OBJECT_TYPE_ITEM )
    {
        // Attach the rope to the hook.
        object oNewRope = AttachHook(oRope, oTarget, oActivator, ROPE_VALIDATE_HOOK);

        if ( oNewRope == OBJECT_INVALID )
            // Invalid target, apparently.
            FloatingTextStrRefOnCreature(83384, oActivator, FALSE); // * Failure - Invalid Target *
    }

    // Prohibit other uses while mounted.
    // This is for both realism and because some custom animations are overwritten
    // by jousting animations when mounted.
    else if ( HorseGetIsMounted(oActivator) )
        FloatingTextStringOnCreature("You must dismount first.", oActivator, FALSE);

    else
    {
        // This is an attempt to attach the rope to a pit.
        // Make sure we have the required equipment.
        object oSpikes = GetItemPossessedBy(oActivator, "crpi_ironspikes");
        object oMallet = GetItemPossessedBy(oActivator, "crpi_spk_mallet");

        if ( oSpikes == OBJECT_INVALID  ||  oMallet == OBJECT_INVALID )
            FloatingTextStringOnCreature("You need mallet and spikes to secure the rope.",
                                         oActivator, FALSE);
        else
        {
            // Find the real target.
            object oRealTarget = GetNearestPitTarget(lTarget, oActivator);
            string sTag = GetTag(oRealTarget);

            if ( sTag != "PIT" )
                // No valid target found.
                FloatingTextStringOnCreature("You see no valid targets within range.",
                                             oActivator, FALSE);
            else
                // Lower the rope.
                AssignCommand(oActivator, AnimateLowerRope(oRope, oRealTarget, oMallet, oSpikes));
        }
    }
}


// -----------------------------------------------------------------------------


// Reduces the stack size of oStack by 1. If this pushes the stack size down to
// zero, oStack is destroyed.
void ConsumeOneItem(object oStack)
{
    int nStackSize = GetItemStackSize(oStack);

    // Do we destroy or just reduce the stack size?
    if ( nStackSize == 1 )
        DestroyObject(oStack);
    else
        SetItemStackSize(oStack, nStackSize-1);
}


// Animations and the creation of the rope placeables for a "down" transition.
void AnimateLowerRope(object oRope, object oTarget, object oMallet, object oSpikes)
{
    ClearAllActions();

    // Make sure the mallet is equipped.
    if ( oMallet != GetItemInSlot(INVENTORY_SLOT_RIGHTHAND) )
        ActionEquipItem(oMallet, INVENTORY_SLOT_RIGHTHAND);

    // Hammer in a spike.
    ActionMoveToObject(oTarget, FALSE, 2.0);
    ActionDoCommand(SetFacingPoint(GetPosition(oTarget)));
    ActionPlayAnimation(ANIMATION_LOOPING_SPIKE_LOW, 1.0, 1.0);
    PlaySound("as_cv_minepick2"); // Uses the action queue.
    ActionPlayAnimation(ANIMATION_LOOPING_SPIKE_LOW, 1.0, 3.0);
    ActionDoCommand(ConsumeOneItem(oSpikes));

    // Actually lower the rope.
    ActionDoCommand(LowerRope(oRope, oTarget));
    ActionPlayAnimation(ANIMATION_LOOPING_SPIKE_LOW, 1.0, 2.0);
}

