// advance zombie quest if PC has the quest
#include "noc_quest_inc"
void main()
{
    object killer = GetLastKiller();
    object master = GetMaster(killer);
    object pc = killer;
    if ( GetIsObjectValid(master) )
        pc = master;
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token,"pir_zombie_quest") == 1)
        ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
            "pir_zombie_quest", 2);

    ExecuteScript("tk_zomb_ondeath", OBJECT_SELF);
}
