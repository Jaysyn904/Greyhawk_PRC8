// PC completed zombie quest
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_zombie_quest", 3, 100, 100);
}
