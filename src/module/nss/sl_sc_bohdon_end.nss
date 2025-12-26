// SL_Bohdon starting conditional: After quest wrapped up in Critwall.
#include "x1_inc_plot"

int StartingConditional()
{
    return GetLocalObject(OBJECT_SELF, "RESCUED_BY") == GetPCSpeaker();
}

