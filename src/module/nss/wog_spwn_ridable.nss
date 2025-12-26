// OnSpawn script for placed horses so they are hooked into WoG
// horse scripts
#include "wog_horse_inc"
void main()
{
    SetHorseVars(OBJECT_SELF);
    ExecuteScript("nw_ch_ac9", OBJECT_SELF);
}
