// 5.3 changed public cd key to player name
#include "hc_inc_helper"

void main()
{
    if(!GetLocalInt(GetModule(),"SINGLECHARACTER"))
    {
        SendMessageToPC(OBJECT_SELF,"This is not a single player server.");
        return;
    }

    object oMyTarget = GetLocalObject(OBJECT_SELF,"HCRHtarget");

    HCRDeletePersistentString(GetModule(),"SINGLECHARACTER"+GetPCPlayerName(oMyTarget));
    BootPC(oMyTarget);
    SendMessageToPC(OBJECT_SELF,"The player is reset.");
}
