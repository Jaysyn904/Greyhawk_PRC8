// Actions Taken:
// Apply the new "original" name.

#include "tk_tbc_include"

void main()
{
    string sNewName = GetLocalString(OBJECT_SELF, TBC_RESPONSE);

    // Abort if no new name given.
    if ( sNewName == "" )
        return;

    // Set the new "original" name.
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    SetName(oItem, sNewName);
    SetLocalString(oItem, "TK_ITEMNAMER_OriginalName", sNewName);
}
