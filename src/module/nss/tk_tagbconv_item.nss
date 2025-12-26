//::///////////////////////////////////////////////
//:: tk_tagbconv_item
//::
//:: Tag-based script.
//:://////////////////////////////////////////////
/*
    Causes a player to start a self-conversation
    upon item activation. The target of the
    activation must be a item. If the activator
    is not a DM, he target must also be possessed
    and identified.

    Individual items can be marked as invalid
    targets with a local integer. The name of
    this local variable is the name of the
    conversation to be used in ALL CAPS, followed
    by "_Exclude" (or by "_Excluded").

    The name of the conversation to be used is
    characters 17 through 32 of the item's tag.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: August 27, 2008
//:://////////////////////////////////////////////


#include "x2_inc_switches"
#include "tk_tbc_include"


void main()
{
    // We're only implementing activation.
    if ( X2_ITEM_EVENT_ACTIVATE != GetUserDefinedItemEventNumber() )
        return;

    // Signal that the script handled this.
    SetExecutedScriptReturnValue();

    object oItem = GetItemActivated();
    object oPC = GetItemActivator();
    object oTarget = GetItemActivatedTarget();
    string sSubTag = GetSubString(GetTag(oItem), 16, 16);

    // Check: Valid target.
    if ( OBJECT_TYPE_ITEM != GetObjectType(oTarget) )
    {
        FloatingTextStrRefOnCreature(83384, oPC, FALSE);   // "* Failure - Invalid Target *"
        return;
    }

    // Non-DM checks:
    if ( !GetIsDM(oPC) )
    {
        // Check: Target is currently possessed.
        if ( GetItemPossessor(oTarget) != oPC )
        {
            FloatingTextStrRefOnCreature(83354, oPC, FALSE);   // "* Failure: Item must be in your possession *"
            return;
        }
        // Check: Target is identified.
        if ( !GetIdentified(oTarget) )
        {
            FloatingTextStringOnCreature("* Failure: Item must be identified *", oPC, FALSE);
            return;
        }
    }

    // Check: Target is not excluded.
    // (This gives a module builder a way to exclude key items from this script.)
    // (DMs can override this by manually clearing the local variable.)
    if ( GetLocalInt(oTarget, GetStringUpperCase(sSubTag) + "_Exclude")  ||
         GetLocalInt(oTarget, GetStringUpperCase(sSubTag) + "_Excluded") )
    {
        FloatingTextStringOnCreature("* Failure: " + GetName(oTarget) + " is not approved for this activity *", oPC, FALSE);
        return;
    }

    // Store details of the activation.
    SetLocalObject(oPC, TBC_ACTIVATED, oItem);
    SetLocalObject(oPC, TBC_TARGET, oTarget);
    SetLocalLocation(oPC, TBC_TARGET_LOC, GetItemActivatedTargetLocation());

    // Start the conversation based on the rest of the item's tag.
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionStartConversation(oPC, sSubTag, TRUE, FALSE));
}

