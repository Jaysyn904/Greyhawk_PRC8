// PC took witch quest
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_zombie_quest", 4);
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_witch_quest", 1);
}
