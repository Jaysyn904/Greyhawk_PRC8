// On user-defined event handler for the "Swallowed Alive!" area.
// One event is defined -- 200, for the death of the dinichthys. This event
// frees everyone trapped inside.

#include "tk_inc_water"

void main()
{
    // Double check the event number.
    if ( GetUserDefinedEventNumber() != 200 )
        return;

    // Return all trapped creatures to the ocean.
    location lReturn = GetLocalLocation(OBJECT_SELF, "DeathLocation");
    object oTrapped = GetFirstObjectInArea();
    if ( GetIsObjectValid(GetAreaFromLocation(lReturn)) )
        // Location transmitted from dinicthys is valid. Use it.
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
}

