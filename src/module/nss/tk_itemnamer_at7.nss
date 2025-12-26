// Actions Taken:
// Append to the description.

#include "tk_tbc_include"

void main()
{
    string sNewDesc = GetLocalString(OBJECT_SELF, TBC_RESPONSE);

    // Abort if no new description given.
    if ( sNewDesc == "" )
        return;

    // Set the description.
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    SetDescription(oItem, GetDescription(oItem) + "\n" + sNewDesc);
}
