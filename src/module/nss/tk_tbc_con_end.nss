// Krit's generic tag-based conversation ender.

// Deletes all local variables used in the conversation (for tidiness).

#include "tk_tbc_include"

void main()
{
    DeleteLocalInt(OBJECT_SELF, TBC_SELECTION);
    DeleteLocalObject(OBJECT_SELF, TBC_ACTIVATED);
    DeleteLocalObject(OBJECT_SELF, TBC_TARGET);
    DeleteLocalLocation(OBJECT_SELF, TBC_TARGET_LOC);
}

