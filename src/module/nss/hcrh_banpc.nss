// 5.3 changed public cd key to player name
#include "hc_inc_helper"

void main()
{
    object oMyTarget = GetLocalObject(OBJECT_SELF,"HCRHtarget");

    SendMessageToPC(OBJECT_SELF,"That player is banned till server restart.");
    SendMessageToAllDMs(GetName(OBJECT_SELF)+" just banned "+GetName(oMyTarget));
    HCRSetPersistentInt(GetModule(),"BANNED"+GetPCPlayerName(oMyTarget),1);
    BootPC(oMyTarget);
}
