#include "ls_party"

int StartingConditional()
{
    // Get the PC who is involved in this conversation
    object oPC = GetPCSpeaker();

    // Check a local variable.
    if ( GetPartyInt(oPC, "SpeakOnce") != 0 )
        return FALSE;

    // If we make it this far, we have passed all tests.
    return TRUE;
}

