// Script Conditional:
// TRUE if the PC speaker has the Curse Song feat.

int StartingConditional()
{
    return GetHasFeat(FEAT_CURSE_SONG, GetPCSpeaker());
}
