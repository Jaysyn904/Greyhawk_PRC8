// Actions Taken:
// Revert to the "original" name.

#include "tk_tbc_include"

void main()
{
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    SetName(oItem, GetLocalString(oItem, "TK_ITEMNAMER_OriginalName"));
}
