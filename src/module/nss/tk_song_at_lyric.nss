// Actions Taken:
// Pause conversation until the PC speaker says something.
// Record response as a line of lyrics.

#include "tk_listener_i0"
#include "tk_song_inc"

void main()
{
    // Get the line number.
    int nLine = GetLocalInt(OBJECT_SELF, LYRICS_LOCAL_COUNT);
    // Get the line from the PC.
    GetResponse(LYRICS_LOCAL_LINE + IntToString(nLine), GetPCSpeaker());
    // Update the count of lines.
    SetLocalInt(OBJECT_SELF, LYRICS_LOCAL_COUNT, nLine+1);
}

