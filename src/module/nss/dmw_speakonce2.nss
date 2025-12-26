#include "x0_i0_partywide"

void main()
{
    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Set a local integer.
    SetLocalIntOnAll(oPC, "SpeakOnce", 1);
}
