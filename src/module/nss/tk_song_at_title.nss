// Actions Taken:
// Pause conversation until the PC speaker says something.
// Record response as the lyrics' title.

#include "tk_listener_i0"
#include "tk_song_inc"

void main()
{
    GetResponse(LYRICS_LOCAL_TITLE, GetPCSpeaker());
}
