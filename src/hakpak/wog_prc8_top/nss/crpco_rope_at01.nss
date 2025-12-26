// Actions taken -- climb down a rope.

#include "crp_inc_rope"
#include "x3_inc_horse"

void main()
{
    object oRopeTop = OBJECT_SELF;
    object oPC = GetPCSpeaker();

    // Cannot climb while mounted.
    if ( HorseGetIsMounted(oPC) )
    {
        FloatingTextStringOnCreature("You cannot climb while mounted.", oPC, FALSE);
        return;
    }
    // Cannot climb while encumbered.
    if ( GetIsEncumbered(oPC) )
    {
        FloatingTextStringOnCreature("You cannot climb while encumbered.", oPC, FALSE);
        return;
    }

    // Prevent horses from following.
    HorseHitchHorses(OBJECT_INVALID, oPC, GetLocation(oPC));

    // Assign climbing down to the PC speaker.
    AssignCommand(oPC, ActionMoveToObject(oRopeTop));
    AssignCommand(oPC, ActionDoCommand(EnterPit(oRopeTop)));
}

