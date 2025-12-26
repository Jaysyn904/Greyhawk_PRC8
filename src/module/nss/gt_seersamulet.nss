// The Seer of Urnst's amulet tag-based script.


#include "tk_utils"
#include "x2_inc_switches"


// Returns TRUE if oPC is in one of the Ghost Tower areas (the areas where
// the amulet will function).
int IsInInverness(object oPC);


void main()
{
    // We are handling activation and only activation.
    int nEvent = GetUserDefinedItemEventNumber();
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();
    if ( nEvent != X2_ITEM_EVENT_ACTIVATE )
        return;

    object oPC = GetItemActivator();
    object oArea = GetArea(oPC);
    object oTarget = GetWaypointByTag("GT_SeersRecall");
    effect eTeleportVFX = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);

    // Only usable in Inverness areas.
    if ( !IsInInverness(oPC) )
    {
        FloatingTextStringOnCreature("The Seer's magic cannot locate you here.", oPC,FALSE);
        return;
    }

    // A little pizzazz as the Seer reaches into Inverness' seals.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_DISPEL_DISJUNCTION),
                          GetLocation(oPC));

    // Iterate through the PCs in the party.
    // (NPCs will follow since there is an area change.)
    object oParty = GetFirstFactionMember(oPC);
    while ( GetIsObjectValid(oParty) )
    {
        if ( IsInInverness(oParty) )
        {
            // Back to the Seer.
            DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eTeleportVFX, oParty));
            AssignCommand(oParty, DelayCommand(4.0, AlwaysJump(oTarget)));
        }
        // Update the loop.
        oParty = GetNextFactionMember(oPC);
    }
}


// Returns TRUE if oPC is in one of the Ghost Tower areas (the areas where
// the amulet will function).
int IsInInverness(object oPC)
{
    object oArea = GetArea(oPC);
    string sTag = GetTag(oArea);
    string sNamePrefix = GetStringLeft(GetName(oArea), 12);

    // All Inverness areas' names start with "Inverness - ", aside from the
    // exterior area (the old ruins).
    return sNamePrefix == "Inverness - "  ||
           sTag == "GT_OldRuins";
}

