// tk_inc_water
// Common funcitonality for the drowning mechanism used in deep water.
// Created for World of Greyhawk.
#include "prc_inc_racial"

//:: void main () {}

// Checks to see if the creature is going from one water area to another.
// This also clears the flag for that status, so only call this once per transition!
int CheckWater2Water(object oCreature);
int CheckWater2Water(object oCreature)
{
    if ( !GetLocalInt(oCreature, "WaterToWaterTransition") )
        return FALSE;

    // Clear the flag before returning truth.
    DeleteLocalInt(oCreature, "WaterToWaterTransition");
    return TRUE;
}

// Call this before sending a PC from one water area to another.
// This will prevent odd behavior, such as a potion of water breathing running out.
void SetWater2Water(object oCreature);
void SetWater2Water(object oCreature)
{
    SetLocalInt(oCreature, "WaterToWaterTransition", TRUE);
}

// Call this to unflag the item-based water breathing.
void ClearWaterBreatheFromItem(object oCreature);
void ClearWaterBreatheFromItem(object oCreature)
{
    int iItemCount = GetLocalInt(oCreature, "WaterBreathRing");
    SetLocalInt(oCreature, "WaterBreathRing", --iItemCount);
    if ( iItemCount < 1 )
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_BREACH), oCreature);
}

// Call this to flag the item-based water breathing (basically, you become amphibious).
void SetWaterBreatheFromItem(object oCreature);
void SetWaterBreatheFromItem(object oCreature)
{
    int iItemCount = GetLocalInt(oCreature, "WaterBreathRing");
    if ( iItemCount < 1 )
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_CHARM), oCreature);
    SetLocalInt(oCreature, "WaterBreathRing", ++iItemCount);
}


// Tests to see if oTarget can breathe water (e.g. via a water breathing potion).
int CanBreatheWater(object oTarget);
int CanBreatheWater(object oTarget)
{
    // NOTE: Changes to this function might imply changes to onenter_water.
    //       (That script uses the same conditions, but split across some logic.)

    // Check water breathing potion.
    if ( GetLocalInt(oTarget, "WaterBreath") )
        return TRUE;

    // Check water breathing ring/item.
    if ( GetLocalInt(oTarget, "WaterBreathRing") )
        return TRUE;

    // Creatures that spawn in water areas can breathe water.
    if ( GetLocalInt(oTarget, "UnderwaterNative") )
        return TRUE;

    // By default, you cannot breathe water, fool!
    return FALSE;
}

// Test for a creature needing to breathe / being subject to drowning on the
// basis of type of creature (i.e. race, but appearance could be added if
// needed).
int NeedsToBreathe(object oCreature);
int NeedsToBreathe(object oCreature)
{
    // Creature test.
    // Uncomment if needed. Should not be needed with the current setup, though.
    //if ( GetObjectType(oCreature) != OBJECT_TYPE_CREATURE )
    //    return FALSE;

    // Racial test.
    switch ( MyPRCGetRacialType(oCreature) )
    {
        case RACIAL_TYPE_CONSTRUCT:
        case RACIAL_TYPE_ELEMENTAL:
        case RACIAL_TYPE_OOZE:
        case RACIAL_TYPE_UNDEAD:
                return FALSE;
    }

    // Appearance test.
    // If needed, check for the fishy appearances. However, I think this
    // is currently a waste of CPU time as there is not currently a way
    // for a PC to become a fish, nor for a PC to bring a fishy associate
    // to the water plane. So I'm not going to code this now.

    // Everyone else needs air.
    return TRUE;
}

