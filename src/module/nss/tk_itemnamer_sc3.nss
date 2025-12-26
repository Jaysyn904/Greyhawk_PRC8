// Script Conditional:
// TRUE if the itemnamer target has an etched original name.

#include "tk_tbc_include"

int StartingConditional()
{
    // Only DMs can access this functionality.
    if ( !GetIsDM(GetPCSpeaker()) )
        return FALSE;

    // Get the etched original name.
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    string sOrigName = GetLocalString(oItem, "TK_ITEMNAMER_OriginalName");
    if ( sOrigName == "" )
        // No etched name.
        return FALSE;

    // Store the true original name in a custom token.
    string sTrueName = GetName(oItem, TRUE);
    SetCustomToken(1147, sTrueName);
    // Return TRUE if the true original name is different.
    return sTrueName != sOrigName;
}
