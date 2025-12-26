// This is the area-specific respawn script for the room of the Soul Gem.
// It prevents the respawning of those killed by the sould gem's special attack
// until the Soul Gem is captured or no one is left alive in the area.


#include "x2_inc_switches"


void main()
{
    object oRespawner = GetLastRespawnButtonPresser();
    object oArea = GetArea(oRespawner);

    // Check for living creatures in the area.
    // (Not allowed to respawn while the Soul Gem is fighting, and
    // do not want to respawn before the Seer's amulet is used.)
    if ( GetArea(GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, oRespawner))
         != oArea )
    {
        // Nobody left alive, so allow a normal respawn.
        // But first, make sure we are not flagged as a Soul Gem victim.
        DeleteLocalInt(oRespawner, "SoulGem_Victim");
        return;
    }

    // Block the respawn.
    SetExecutedScriptReturnValue();

    // Provide some feedback.
    if ( GetLocalInt(oArea, "SoulGem_Captured") )
        // You don't want to miss the end scene, do you?
        FloatingTextStringOnCreature("Respawning is not recommended at this time.", oRespawner, FALSE);
    else
        // You can't just leave the Soul Gem fight.
        FloatingTextStringOnCreature("The Soul Gem will not let your soul find its anchor.", oRespawner, FALSE);
}

