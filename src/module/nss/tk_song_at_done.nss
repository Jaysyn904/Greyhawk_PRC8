// Actions Taken:
// Create a lyrics item with the song just written.

#include "tk_listener_i0"
#include "tk_song_inc"

void main()
{
    // Create a lyrics item.
    object oLyrics = CreateItemOnObject(
                        GetLocalString(OBJECT_SELF, LYRICS_LOCAL_RESREF),
                        GetPCSpeaker());

    // Add the title of this song to the item's name.
    SetName(oLyrics, GetName(oLyrics) + ": " +
                     GetLocalString(OBJECT_SELF, LYRICS_LOCAL_TITLE));

    // Record the number of lines on the item.
    int nCount = GetLocalInt(OBJECT_SELF, LYRICS_LOCAL_COUNT);
    SetLocalInt(oLyrics, LYRICS_LOCAL_COUNT, nCount);

    // Record the actual lyrics on the item.
    while ( nCount-- > 0 )
        SetLocalString(oLyrics, LYRICS_LOCAL_LINE + IntToString(nCount),
                       GetLocalString(OBJECT_SELF, LYRICS_LOCAL_LINE + IntToString(nCount)));
}
