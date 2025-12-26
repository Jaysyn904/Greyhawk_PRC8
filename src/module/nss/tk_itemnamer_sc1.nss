// Script Conditional:
// Not a real conditional, just sets a custom token.

#include "tk_tbc_include"

int StartingConditional()
{
    SetCustomToken(1145, GetName(GetLocalObject(OBJECT_SELF, TBC_TARGET)));
    return TRUE;
}
