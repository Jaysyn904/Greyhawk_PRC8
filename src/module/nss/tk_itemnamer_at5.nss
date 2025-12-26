// Actions Taken:
// Revert to the true original name.

#include "tk_tbc_include"

void main()
{
    object oItem = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    DeleteLocalString(oItem, "TK_ITEMNAMER_OriginalName");
    SetName(oItem);
}
