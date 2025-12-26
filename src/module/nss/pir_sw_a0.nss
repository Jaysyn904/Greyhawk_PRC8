// PC introduced to Shipwreck
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
        "pir_sw_intro", 1);
}
