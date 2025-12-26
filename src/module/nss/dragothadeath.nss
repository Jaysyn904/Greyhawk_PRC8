
// Put this script OnDeath.
// Hpefully this works-- destroys his energy door, awards xp, and hopefully
// still fires off the normal ondeath script

#include "x0_i0_partywide"


void main()
{
    ExecuteScript("nw_c2_default7", OBJECT_SELF);
    object oTarget;
    effect eVFX;

    // Get the creature who triggered this event.
    object oPC = GetLastKiller();

    // We are really interested in the ultimate master of the killer.
    while ( GetMaster(oPC) != OBJECT_INVALID )
        oPC = GetMaster(oPC);

    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Destroy an object (not fully effective until this script ends).

    eVFX = EffectVisualEffect(VFX_FNF_DISPEL_DISJUNCTION);
    oTarget = GetObjectByTag("DragothasEnergy");
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oTarget));
    DelayCommand(1.0, DestroyObject(oTarget, 3.0));

    // Give 10000 experience (to party) to the PC.
    GiveXPToAll(oPC, 10000);

    // Send a message to the player's chat window.
    DelayCommand(2.0, SendMessageToPC(oPC, "A great evil has been vanquished!"));

    // Make changes to the PC's area's background music.
    DelayCommand(3.0, MusicBackgroundChangeDay(GetArea(oPC), 93));
    DelayCommand(3.0, MusicBackgroundChangeNight(GetArea(oPC), 93));
    DelayCommand(3.0, MusicBackgroundPlay(GetArea(oPC)));
}

