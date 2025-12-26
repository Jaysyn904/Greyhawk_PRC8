// Actions Taken:
// Initialize ourselves to record Curse Song lyrics.

#include "tk_listener_i0"
#include "tk_song_inc"

void main()
{
    // Set the blueprint of the item that will be created.
    SetLocalString(OBJECT_SELF, LYRICS_LOCAL_RESREF, "tk_curselyrics");
    // Start with no lines written.
    SetLocalInt(OBJECT_SELF, LYRICS_LOCAL_COUNT, 0);
}
