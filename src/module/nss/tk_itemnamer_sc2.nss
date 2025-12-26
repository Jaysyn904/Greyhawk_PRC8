// Script Conditional:
// TRUE if the itemnamer target no longer has its original name.

#include "tk_tbc_include"

int StartingConditional()
{
    // Get the original name.
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    string sOrigName = GetLocalString(oItem, "TK_ITEMNAMER_OriginalName");
    if ( sOrigName == "" )
        sOrigName = GetName(oItem, TRUE);

    // Store the original name in a custom token.
    SetCustomToken(1146, sOrigName);
    // Return TRUE if the current name is different.
    return GetName(oItem) != sOrigName;
}
