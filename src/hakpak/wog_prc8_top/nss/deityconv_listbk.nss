// Continues the list of available deities (altar of worship convo) with the previous batch.

#include "deityconv_inc"

void main()
{
    ContinueDeityListTokens(GetPCSpeaker(), TRUE);
}
