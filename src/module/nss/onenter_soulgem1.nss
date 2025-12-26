#include "x3_inc_horse"

void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Only fire when first entering the room
    if ( GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    // Make first (non-horse) henchmen exclaim.
    int nHench = 1;
    object oHench = GetHenchman(oPC, 1);
    while ( oHench != OBJECT_INVALID  &&  HorseGetIsAMount(oHench) )
        oHench = GetHenchman(oPC, ++nHench);
    AssignCommand(oHench, ActionSpeakString("There it is - the Soul Gem!"));

    // Make second (non-horse) henchmen exclaim.
    oHench = GetHenchman(oPC, ++nHench);
    while ( oHench != OBJECT_INVALID  &&  HorseGetIsAMount(oHench) )
        oHench = GetHenchman(oPC, ++nHench);
    DelayCommand(3.0, AssignCommand(oHench, ActionSpeakString("Quickly now, lest our souls be stolen...")));
}

