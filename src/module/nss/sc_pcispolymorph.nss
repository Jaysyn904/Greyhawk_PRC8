// "Text appears when" the PC speaker is polymorphed.
// (Useful if a conversation needs to get a PC's true race.)

#include "prc_inc_spells"
#include "x0_i0_match"


int StartingConditional()
{
    return PRCGetHasEffect(EFFECT_TYPE_POLYMORPH, GetPCSpeaker());
}
