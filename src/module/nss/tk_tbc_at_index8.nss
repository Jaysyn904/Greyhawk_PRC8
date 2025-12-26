// Krit's generic conversation.
// Adds an "8" to the right of the numeric selection.

#include "tk_tbc_include"

void main()
{
    SetLocalInt(OBJECT_SELF, TBC_SELECTION,
        10 * GetLocalInt(OBJECT_SELF, TBC_SELECTION) + 8);
}

