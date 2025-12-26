// permanently change chest to be a regular placeable container
#include "_mod_include"

location pickLocation(object pc, object sw);

void main()
{
    object sw = GetLastSpeaker();
    object pc = GetPCSpeaker();
    object chestP = GetLocalObject(pc, "LostChest");
    if ( !GetIsObjectValid(chestP) )
    {
        SendMessageToPC(pc, "BUG (a7): failed to find chest placeable - please report");
        return;
    }


    object chestI;

    // fix as container (see pir_lostchesti)
    SetLocalInt(chestI, "DestroyOnEmpty", TRUE);

}
