// Sets the PC speaker's deity to what is represented in the sixth token.

#include "deityconv_inc"

void main()
{
    object oSelf = OBJECT_SELF;
    object oPC = GetPCSpeaker();
    string sPCCode = ObjectToString(oPC);

    // Get the deity associated with the sixth token.
    int nDeity = GetLocalInt(oSelf, sPCCode + "_DeityList_" +
                    IntToString(GetLocalInt(oSelf, sPCCode + "_DeityList_Begin") + 5));
    string sDeity = GetDeityName(nDeity);

    // Record sDeity as oPC's deity.
    SetDeity(oPC, sDeity);

    // Also make sure the associated token has the correct name (a precaution for multiplayer).
    SetCustomToken(TOKENLIST_START + 5, sDeity);
}

