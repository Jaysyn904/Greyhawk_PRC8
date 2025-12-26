// Implements falling into the pit that was the central tower of Inverness.


#include "x3_inc_horse"
#include "nw_i0_spells"


// The delay for the jump into the pit.
const float JUMP_DELAY = 2.0;


// Clears the caller's action queue and jumps to oDestination.
void ClearAndJump(object oDestination, int nRetries = 0);


void main()
{
    object oPC = GetPCSpeaker();

    // Jump into the pit.
     DelayCommand(0.5, FadeToBlack(oPC, FADE_SPEED_FAST));
     AssignCommand(oPC, DelayCommand(JUMP_DELAY,
        ClearAndJump(GetWaypointByTag("WP_DeepPit"))));

    // Release henchmen (if any).
    object oAssoc = GetHenchman(oPC);
    while ( oAssoc != OBJECT_INVALID )
    {
        // Non-horse henchmen are assumed to have a rope even if the PC does not.
        if ( !HorseGetIsAMount(oAssoc) )
            SetLocalInt(oPC, "HenchRope", TRUE);
        // Release the henchman and keep it from following.
        RemoveHenchman(oPC, oAssoc);
        AssignCommand(oAssoc, ClearAllActions());
        // Get the new first henchman.
        oAssoc = GetHenchman(oPC);
    }

    // Release dominated creature.
    oAssoc = GetAssociate(ASSOCIATE_TYPE_DOMINATED, oPC);
    RemoveSpecificEffect(EFFECT_TYPE_DOMINATED, oAssoc);
    AssignCommand(oAssoc, ClearAllActions());

    // Jump remaining associates to an inaccessible part of the pit area.
    // (Since they are forced by the game engine to go into the pit area.)
    object oAssocDest = GetWaypointByTag("WP_DeepPit_Assoc");
    // Hackish loop. Associate type 2 is animal companion, 3 is familiar, 4 is summons.
    int nAssocType = 1;
    while ( nAssocType++ < 4 )
    {
        oAssoc = GetAssociate(nAssocType, oPC);
        AssignCommand(oAssoc, ClearAllActions());
        AssignCommand(oAssoc, DelayCommand(JUMP_DELAY, ClearAndJump(oAssocDest, 2)));
    }

    // Collapse the rubble.
    ExecuteScript("gt_rubblecollaps", OBJECT_SELF);
}


// Clears the caller's action queue and jumps to oDestination.
void ClearAndJump(object oDestination, int nRetries = 0)
{
    ClearAllActions();
    JumpToObject(oDestination);

    if ( nRetries > 0 )
        DelayCommand(JUMP_DELAY, ClearAndJump(oDestination, nRetries-1));
}

