// Pseudo-heartbeat to implement "splash damage" from the lava's flames.
// Multiple triggers will be used, and each one acts independently, so
// keep overlaps to a minimum (otherwise the PCs will get hit by damage
// twice as fast as intended).
void FirePHB(object oTarget);


// Local variable names.
const string sRunningLV = "GT_FIRE_PseudoRunning_";


void main()
{
    object oEnterer = GetEnteringObject();

    // Don't bother with the GT_ creatures -- they're immune.
    if ( GetStringLeft(GetTag(oEnterer), 7) == "GT_Fire" )
        return;

    // Start the psuedo-heartbeat if needed.
    if ( !GetLocalInt(OBJECT_SELF, sRunningLV + ObjectToString(oEnterer)) )
    {
        // Random starting delay (0 to 5.9 seconds).
        float fDelay = IntToFloat(Random(60)) / 10.0;
        DelayCommand(fDelay, FirePHB(oEnterer));
        SetLocalInt(OBJECT_SELF, sRunningLV + ObjectToString(oEnterer) , TRUE);
    }
}


// Pseudo-heartbeat to implement "splash damage" from the lava's flames.
// Multiple triggers will be used, and each one acts independently, so
// keep overlaps to a minimum (otherwise the PCs will get hit by damage
// twice as fast as intended).
void FirePHB(object oTarget)
{
    object oTrigger = OBJECT_SELF;

    // Check for having left the trigger. (Should also detect logouts.)
    if ( !GetIsInSubArea(oTarget, oTrigger) )
    {
        // Abort.
        DeleteLocalInt(oTrigger, sRunningLV + ObjectToString(oTarget));
        return;
    }

    // Let's not kick a dead horse....
    // (Don't abort because a raise might come along, but only bother with
    // the splash damage this go around if not totally dead.)
    if ( GetCurrentHitPoints(oTarget) > -10 )
    {
        // Various feedback options.
        string sFeedback = "The heat emanating from the lava and fire pools is extremely intense!";
        switch ( Random(4) ) // Twice the number of alternatives gives a 50% chance of using the above.
        {
            case 1: sFeedback = "The lava splashes your feet!"; break;
            case 2: if ( GetLevelByClass(CLASS_TYPE_PALEMASTER, oTarget) > 5 ) // Palemaster fun. :)
                        sFeedback = "Flames lick out and char your bony arm!";
                    else
                        sFeedback = "Flames lick out and singe your arm!";
                    break;
        }
        FloatingTextStringOnCreature(sFeedback, oTarget, FALSE);

        // Splash!
        object oFireSource = GetNearestObjectByTag("FlameMedium", oTarget);
        if ( oFireSource == OBJECT_INVALID )
            // Safety measure.
            oFireSource = GetArea(oTarget);
        AssignCommand(oFireSource, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectDamage(d6(2), DAMAGE_TYPE_FIRE),
                                        oTarget));
        // Visual effect:
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FLAME_M), oTarget);
    }

    // Recursion. Slightly randomized.
    float fDelay = 5.0 + IntToFloat(d4(4)) / 10.0; // Average: 6.0, variance: +/- 0.6
    DelayCommand(fDelay, FirePHB(oTarget));
}

