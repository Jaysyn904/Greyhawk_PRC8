//::///////////////////////////////////////////////
//:: ee_earth_hb
//:://////////////////////////////////////////////
/*
    Heartbeat event handler for the earth elementals
    of the Temple of Elemental Evil.

    This basically removes some "fluff" from the
    standard heartbeat script and invokes the
    elemental's cyclic waypoint walking instead
    of the standard back-and-forth.

    There is also a despawner for when no PCs are
    left in the area.
*/
//:://////////////////////////////////////////////


#include "x0_i0_match"
#include "ee_earth_inc"
#include "prc_inc_spells"


void main()
{
    object oSelf = OBJECT_SELF; // For efficiency.


    // Skip the usual AI check -- we will despawn if no PCs are in the area.
    // Instead, despawn if we were tricked into leaving our home area.
    if ( GetArea(oSelf) != GetLocalObject(oSelf, LV_AREA) )
    {
        // Destroy self and reset the spawn.
        DeleteLocalObject(GetLocalObject(oSelf, LV_ORIGIN), LV_ELEMENTAL);
        DestroyObject(oSelf);
        return;
    }

    // If in combat or sleeping, do not interrupt it.
    if ( GetIsInCombat(oSelf)  ||  PRCGetHasEffect(EFFECT_TYPE_SLEEP, oSelf) )
        return;

    // Check for nearest enemy.
    object oEnemy = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, oSelf);
    if ( oEnemy == OBJECT_INVALID )
        oEnemy = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, oSelf, 1,
                                    CREATURE_TYPE_IS_ALIVE, FALSE);
    float fDistance = GetDistanceToObject(oEnemy);

    // First check: no enemies in the area.
    if ( fDistance < 0.0 )
    {
        // Also ensure that there are no (non-hostile) PCs in the area.
        if ( OBJECT_INVALID == GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, TRUE, oSelf, 1, CREATURE_TYPE_IS_ALIVE, TRUE)  &&
             OBJECT_INVALID == GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, TRUE, oSelf, 1, CREATURE_TYPE_IS_ALIVE, FALSE) )
        {
            // Time to burrow back into the earth.
            if ( GetLocalInt(oSelf, LV_STATE) != STATE_APPEASED )
                // Allow immediate respawning.
                DeleteLocalObject(GetLocalObject(oSelf, LV_ORIGIN), LV_ELEMENTAL);
            DestroyObject(oSelf);
        }
    }

    // Second check: should we be fighting?
    else if ( !GetIsDead(oEnemy) )
        switch ( GetLocalInt(oSelf, LV_STATE) )
        {
            case STATE_INITIAL: // In case the state is not set for some reason.
            case STATE_SENTRY:
                    AttackNearestInRange(MAX_RANGE);
                    break;

            case STATE_FRENZY:
                    AttackNearestInRange();
                    break;

            case STATE_FROZEN:
            case STATE_POST:
            case STATE_APPEASED:
                    break;

            default:
                    WalkCyclicWaypoints();
        }

    // If nothing else to do, walk waypoints.
    else
        WalkCyclicWaypoints();
}

