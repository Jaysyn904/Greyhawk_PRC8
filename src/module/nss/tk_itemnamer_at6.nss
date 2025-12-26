// Actions Taken:
// Apply a new description.

#include "tk_tbc_include"

void main()
{
    string sNewDesc = GetLocalString(OBJECT_SELF, TBC_RESPONSE);

    // Abort if no new description given.
    // (If a DM wants to wipe the description, speak a space.)
    if ( sNewDesc == "" )
        return;

    // Set the new description.
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    SetDescription(oItem, sNewDesc);
}
