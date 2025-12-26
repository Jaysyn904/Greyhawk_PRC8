// "Actions Taken" in a conversation with a door.
// This send the PC speaker to the door's transition target, and prevents
// auto-following by others.
// Horses are not permitted through this transition. (They are spooked.)
// This assumes the PC speaker is not mounted since a mounted PC should not
// get to this point in the conversation.


#include "x3_inc_horse"
#include "tk_utils"


void main()
{
    object oPC = GetPCSpeaker();
    object oDestination = GetTransitionTarget(OBJECT_SELF);

    if ( HorseGetHasAHorse(oPC) )
    {
        FloatingTextStringOnCreature("Your horse refuses to enter and will be remain outside.", oPC, FALSE);
        // Leave horses behind.
        object oHitch = GetNearestObjectByTag("X3_HITCHING_POST", oPC);
        HorseHitchHorses(oHitch, oPC, GetLocation(oPC));
        // Jump to the destination.
        AssignCommand(oPC, DelayCommand(0.5, ClearAndJump(oDestination, FALSE, FALSE, TRUE)));
    }
    else
        // Jump to the destination.
        AssignCommand(oPC, ClearAndJump(oDestination, FALSE, FALSE, TRUE));

    // Just in case -- this PC should not be automatically blocked anymore.
    DeleteLocalInt(OBJECT_SELF, "FearSaveFailed_" + ObjectToString(oPC));
}

