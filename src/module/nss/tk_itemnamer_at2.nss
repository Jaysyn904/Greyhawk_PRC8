// Actions Taken:
// Apply the new name.

#include "tk_tbc_include"

void main()
{
    string sNewName = GetLocalString(OBJECT_SELF, TBC_RESPONSE);

    // Abort if no new name given.
    if ( sNewName == "" )
        return;

    // Apply the new name.
    SetName(GetLocalObject(OBJECT_SELF, TBC_TARGET), sNewName);
}
