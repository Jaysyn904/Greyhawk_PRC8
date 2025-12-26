// Actions Taken:
// Sing the lyrics to a Curse Song.

#include "tk_song_inc"

void main()
{
    object oPC = GetPCSpeaker();

    // Standard Bard Song duration.
    int nDuration = 10;
    // Account for Lasting Inspiration.
    if ( GetHasFeat(FEAT_EPIC_LASTING_INSPIRATION, oPC) )
        nDuration *= 10;
    // Account for Lingering Song.
    if ( GetHasFeat(FEAT_LINGERING_SONG, oPC) )
        nDuration += 5;

    // Start singing (no effects).
    AssignCommand(oPC, StartLyrics(nDuration, TRUE));
}
