// PC took Scurvy Jack/chest quest
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_chest_quest", 1); // start
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_witch_quest", 4); //done
    object swtoken = CreateItemOnObject("pir_sw_token", pc);
    if ( !GetIsObjectValid(swtoken) )
    {
        SendMessageToPC( pc, "Failed to create Shipwrecks's token - please report bug in forums");
    }
}
