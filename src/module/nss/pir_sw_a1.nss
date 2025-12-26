// PC took zombie quest (0: not taken, 1: on quest, 2: killed zombies, 3: complete)
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_zombie_quest", 1);
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_sw_intro", 2); // done with base convo items
}
