// On death event handler for the dinicthys stomach lining.
// Frees everyone trapped and deals massive damage to the dinicthys.

#include "tk_inc_Water"


void main()
{
    object oKiller = GetLastKiller();
    object oDinicthys = GetObjectByTag("Dinicthys");

    // Reward the one who broke through.
    GiveXPToCreature(oKiller, 150);

    // Return all trapped creatures to the ocean.
    object oTrapped = GetFirstObjectInArea();
    location lReturn = GetLocation(oDinicthys);
    if ( GetIsObjectValid(GetAreaFromLocation(lReturn)) )
        // Dinicthys' location is valid. Use it.
        while ( oTrapped != OBJECT_INVALID )
        {
            if ( GetObjectType(oTrapped) == OBJECT_TYPE_CREATURE )
            {
                // Get out of here!
                SetWater2Water(oTrapped);
                AssignCommand(oTrapped, ClearAllActions());
                AssignCommand(oTrapped, JumpToLocation(lReturn));
            }

            // Update the loop.
            oTrapped = GetNextObjectInArea();
        }
    else
        // Use the location stored on each creature.
        while ( oTrapped != OBJECT_INVALID )
        {
            if ( GetObjectType(oTrapped) == OBJECT_TYPE_CREATURE )
            {
                // Try to find a valid location to go to.
                lReturn = GetLocalLocation(oTrapped, "LOC_SWALLOWED_PC");
                if ( !GetIsObjectValid(GetAreaFromLocation(lReturn)) )
                    lReturn = GetLocation(GetWaypointByTag("WP_WaterPC"));
                if ( GetIsObjectValid(GetAreaFromLocation(lReturn)) )
                {
                    // Get out of here!
                    SetWater2Water(oTrapped);
                    AssignCommand(oTrapped, ClearAllActions());
                    AssignCommand(oTrapped, JumpToLocation(lReturn));
                }
            }

            // Update the loop.
            oTrapped = GetNextObjectInArea();
        }

    // Propogate damage to dinicthys.
    AssignCommand(oKiller, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                EffectDamage(250, DAMAGE_TYPE_SLASHING),
                                oDinicthys));
}

