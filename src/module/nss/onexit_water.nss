// Used by both the plane of water and the swallowed alive area.


#include "tk_inc_water"
#include "tk_utils"


// Removes all permanent supernatural effects created by oEffectCreator and
// placed on oTarget.
void RemovePermSupEffects(object oTarget, object oEffectCreator=OBJECT_SELF);

// Pseudo-heartbeat that implements water-based creatures "drowning" in air.
// When called from outside itself, the second parameter should probably be
// left at the default.
void AirDrownPHB(object oVictim, int nRoundsLeft=6);


void main()
{
    object oExiter = GetExitingObject();

    // Remove the underwater effects.
    RemovePermSupEffects(oExiter);

    // Preserve the "drowning" settings if we're leaving for another water area.
    if ( !CheckWater2Water(oExiter) )
    {
        // Clear info about drowning.
        DeleteLocalInt(oExiter, "HalfRoundsBeforeDrowning");
        // Water breathing has worn off.
        DeleteLocalInt(oExiter, "WaterBreath");

        // Natives will have trouble in other areas.
        if ( GetLocalInt(oExiter, "UnderwaterNative") )
            DelayCommand(1.0, AirDrownPHB(oExiter));
    }

    // WoG standard area OnExit script.
    ExecuteScript("_ss_area_exit", OBJECT_SELF);
}


// Removes all permanent supernatural effects created by oEffectCreator and
// placed on oTarget.
void RemovePermSupEffects(object oTarget, object oEffectCreator=OBJECT_SELF)
{
    // Loop through the effects on oTarget.
    effect eEffect = GetFirstEffect(oTarget);
    while ( GetIsEffectValid(eEffect) )
    {
        // Is this one to remove?
        if ( GetEffectCreator(eEffect) == oEffectCreator                &&
             GetEffectDurationType(eEffect) == DURATION_TYPE_PERMANENT  &&
             GetEffectSubType(eEffect) == SUBTYPE_SUPERNATURAL )
            // Remove it.
            RemoveEffect(oTarget, eEffect);

        // Update the loop.
        eEffect = GetNextEffect(oTarget);
    }
}


// Pseudo-heartbeat that implements water-based creatures "drowning" in air.
// When called from outside itself, the second parameter should probably be
// left at the default.
//
// The reason for having a pseudo-heartbeat instead of a single longer delay
// is so that we can detect returning to the water in the interim, specifically
// for the case of returning *and leaving a second time* in the interim.
void AirDrownPHB(object oVictim, int nRoundsLeft=6)
{
    object oArea = GetArea(oVictim);

    // Quick recursion if between areas.
    if ( oArea == OBJECT_INVALID )
    {
        DelayCommand(1.0, AirDrownPHB(oVictim, nRoundsLeft));
        return;
    }

    // Abort if back underwater.
    if ( GetLocalInt(oArea, "UnderwaterArea") )
        return;

    if ( nRoundsLeft <= 0 )
    {
        // Uh-oh. Started drowning!
        // Presumably, this is an animal dominated by a PC.
        FloatingTextStringOnCreature(GetName(oVictim) + " is drowning!", GetMaster(oVictim), FALSE);
        AlwaysDamage(oVictim, (1 << -nRoundsLeft) * GetHitDice(oVictim)); // Doubling damage.
        PlayAnimation(ANIMATION_FIREFORGET_SPASM);
    }
    // Recurse. (Death will end this.)
    DelayCommand(6.0, AirDrownPHB(oVictim, nRoundsLeft-1));
}

