// Krit's generic conversation.
// Clears the two rightmost digits of the numeric selection.
// (For the "double back" options that go back two levels.)

#include "tk_tbc_include"

void main()
{
    SetLocalInt(OBJECT_SELF, TBC_SELECTION,
        GetLocalInt(OBJECT_SELF, TBC_SELECTION) / 100);
}

