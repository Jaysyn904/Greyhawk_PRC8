#include "wog_horse_inc"

void main()
{
    object pc = GetPCSpeaker();
    object horse = GetCraftingHorse(pc);
    if ( !GetIsObjectValid(horse) )
    {
        SendMessageToPC(pc, "Lost track of horse while crafting - please report bug");
        return;
    }
    NextHorseAppearance(horse);
}
