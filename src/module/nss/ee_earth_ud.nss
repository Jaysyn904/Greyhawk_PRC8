//::///////////////////////////////////////////////
//:: ee_earth_ud
//:://////////////////////////////////////////////
/*
    Custom events for the earthelementals of the
    Temple of Elemental Evil.

    SPAWN: Initial freeze.
    SPELL CAST AT: Holy word dispels these creatures.

    CUSTOMS: start patrolling, go to post, and
             attack intruders.
*/
//:://////////////////////////////////////////////


#include "ee_earth_inc"
#include "tk_detector_inc"


// -----------------------------------------------------------------------------


void main()
{
    object oSelf = OBJECT_SELF;

    // Determine what kind of event this is.
    switch ( GetUserDefinedEventNumber() )
    {
        // ------------------------------
        case EVENT_USER_DEFINED_PRESPAWN:
             {
                // Record where we started.
                SetLocalObject(oSelf, LV_AREA, GetArea(oSelf));
                // Prepare for future patrolling.
                LookUpWalkWayPoints();
                SetLocalInt(oSelf, "WP_CUR", 1);
                // Prepare to react to intruders.
                TK_CreateDetectorOnObject(oSelf, EVENT_INTRUDER, FloatToInt(MAX_RANGE), FALSE);
                // Make the elemental largely unresponsive for now.
                Freeze(oSelf);
             } break;

        // ------------------------------
        case EVENT_SPELL_CAST_AT:
             {
                // Make sure we can react to attacks.
                // (Possibly redundant with the combat AI, but since this event
                // is being trapped for other reasons, might as well.)
                if ( GetLastSpellHarmful() )
                    Thaw(oSelf);

                // Otherwise, we only care about Word of Faith.
                if ( GetLastSpell() == SPELL_WORD_OF_FAITH )
                {
                    // Option 1: kill ourselves. This means no XP, which
                    // is consistent with the word choice ("dispels") in the
                    // module write-up.
                    ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                SupernaturalEffect(EffectDeath(TRUE)), oSelf);
                    // Option 2: have the caster kill us. This means XP for
                    // the caster.
                    // Be aware that the caster might have already gotten XP
                    // for dousing the elemental with blood, which would make
                    // this a double-dip. (Could be gotten around, though.)
                    //AssignCommand(GetLastSpellCaster(), ApplyEffectToObject(DURATION_TYPE_INSTANT,
                    //            SupernaturalEffect(EffectDeath(TRUE)), oSelf));
                }
             } break;

        // ------------------------------
        case EVENT_DIALOGUE:
                // Prevent interruption of a patrol.
                if ( !GetIsInCombat(oSelf) )
                    WalkCyclicWaypoints();
                break;

        // ------------------------------
        case EVENT_INTRUDER:
             {
                object oIntruder = GetLocalObject(oSelf, TK_DETECTOR_INTRUDER);
                DeleteLocalObject(oSelf, TK_DETECTOR_INTRUDER);

                // Someone got too close. Attack!
                // Well, only if we're not busy squishing someone else...
                if ( GetCurrentAction(oSelf) != ACTION_ATTACKOBJECT  &&  !GetIsDead(oIntruder) )
                {
                    Thaw(oSelf);
                    // The attack needs to be assigned so that it occurs after the thaw.
                    AssignCommand(oSelf, AttackNearestInRange(MAX_RANGE));
                }
             } break;

        // ------------------------------
        case EVENT_PATROL:
             {
                // Walk our waypoints if still initially frozen or were at our post.
                int nState = GetLocalInt(oSelf, LV_STATE);
                if ( nState == STATE_FROZEN  ||  nState == STATE_POST )
                {
                    Thaw(oSelf);
                    // This is assigned so that it occurs after the thaw is effective.
                    AssignCommand(oSelf, WalkCyclicWaypoints());
                }
             } break;

        // ------------------------------
        case EVENT_TO_POST:
             {
                // Only react if we are still in our initial state.
                if ( GetLocalInt(oSelf, LV_STATE) == STATE_FROZEN )
                {
                    Thaw(oSelf);
                    // This is assigned so that it occurs after the thaw is effective.
                    AssignCommand(oSelf, GoToPost(oSelf));
                }
             } break;


        // ------------------------------
        // Unused. Commented out for efficiency.
        //case EVENT_HEARTBEAT:
        //        break;

        //case EVENT_END_COMBAT_ROUND:
        //        break;

        // Unused. Commented out for efficiency.
        //case EVENT_ATTACKED:
        //        break;

        // Unused. Commented out for efficiency.
        //case EVENT_DAMAGED:
        //        break;

        // Unused. Commented out for efficiency.
        //case EVENT_DISTURBED:
        //        break;

    }//switch ( GetUserDefinedEventNumber() )
}

