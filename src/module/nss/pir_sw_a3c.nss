// reward PC for voodoo doll
#include "noc_quest_inc"
void main()
{
    object pc = GetPCSpeaker();
    object voodoo = GetItemPossessedBy(pc, "pir_sw_voodoo");
    if ( GetIsObjectValid(voodoo) )
    {
        DestroyObject(voodoo, 2.0f);
        ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
            "pir_doll_quest", 1, 100, 200);
    }

}
