
#include "x3_inc_horse"

void main()
{
    object pc = GetPCSpeaker();

    if ( GetGold(pc) >= 10 )
    {
        if ( HorseGetIsMounted(pc) )
        {
            // TODO
            //DelayCommand(1.5, AssignCommand(pc, ActionDismount(FALSE, FALSE)));

            SetSkinInt(pc, "STABLED", TRUE);
            string resref = GetSkinString(pc, "LAST_HORSE_RESREF");
            string name = GetSkinString(pc, "LAST_HORSE_NAME");
            SetSkinString(pc, "STABLED_NAME", name);
            SetSkinString(pc, "STABLED_RESREF", resref);
            SendMessageToPC(pc, name + " has been stabled.");
            TakeGoldFromCreature(10, pc, TRUE);
        }
    }
    else
    {
        SendMessageToPC(pc, "You do not have enough gold to stable your horse.");
    }
}
