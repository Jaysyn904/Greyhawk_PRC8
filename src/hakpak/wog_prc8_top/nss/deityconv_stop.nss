// Altar of worship conversation ended. Clean up local variables.

#include "deityconv_inc"

void main()
{
    CleanupDeityList(GetPCSpeaker());
}

