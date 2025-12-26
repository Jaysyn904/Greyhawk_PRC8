#include "wog_horse_inc"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    return CheckHorseSaved(pc);
}
