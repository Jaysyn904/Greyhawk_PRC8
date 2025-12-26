// quest finale with no reward possible
#include "_mod_include"
#include "noc_quest_inc"

void main()
{
    object sw = GetLastSpeaker();
    object pc = GetPCSpeaker();
    object chestP = GetLocalObject(pc, "PIR_LOSTCHEST");
    if ( !GetIsObjectValid(chestP) )
    {
        SendMessageToPC(pc, "BUG (a7): failed to find chest placeable - please report");
        return;
    }

    // make sure all quest vars are marked completed (2 or 4), but no further reward
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_zombie_quest", 4);
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_crab_quest", 2);
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_witch_quest", 4);

    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_chest_quest", 2);

    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_sw_shopper", 0);

    // fix as container (see pir_lostchesti)
    ExecuteScript("pir_lostchest_a1", pc); // normal open from convo script
}
