// Krit's generic conversation.
// Clears the rightmost digit of the numeric selection.
// (For the "Back" options.)

#include "tk_tbc_include"

void main()
{
    SetLocalInt(OBJECT_SELF, TBC_SELECTION,
        GetLocalInt(OBJECT_SELF, TBC_SELECTION) / 10);
}

