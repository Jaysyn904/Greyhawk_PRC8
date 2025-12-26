//::///////////////////////////////////////////////
//:: tk_song_inc
//::
//:: Auxiliary Bard Song include file.
//:://////////////////////////////////////////////
/*
    Include file with functions that enable a Bard
    to sing (speak) lyrics while performing a Bard
    or Curse Song.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: May 21, 2007
//:://////////////////////////////////////////////


#include "colors_inc"


//----------------------------------------------------------
// CONSTANTS
//----------------------------------------------------------

// Tags.
const string LYRICS_TAG = "SongLyrics";
const string CURSE_TAG  = "CurseLyrics";

// Local variables.
const string LYRICS_LOCAL_COUNT  = "LyricsCount";
const string LYRICS_LOCAL_LINE   = "LyricsLine_";
const string LYRICS_LOCAL_RESREF = "LyricsResRef";
const string LYRICS_LOCAL_TITLE  = "LyricsTitle";


//----------------------------------------------------------
// PROTOTYPES
//----------------------------------------------------------


// Causes the caller to start singing lyrics for a Bard or
// Curse song.
// nRounds is the number of rounds the song will last.
// bCurse is TRUE if the Song is a Curse Song.
// Entry point to lyric functions from the Song scripts.
void StartLyrics(int nRounds, int bCurse=FALSE);

// Returns the first item encountered in the inventory of oSource
// that has tag sTag.
// Returns OBJECT_INVALID if no matching item is found.
// If bExcludeSubContainers is TRUE, then items in bags, etc. are
// skipped.
object GetItemInInventoryByTag(string sTag, object oSource=OBJECT_SELF, int bExcludeSubContainers=FALSE);


//----------------------------------------------------------
// FUNCTIONS
//----------------------------------------------------------


//----------------------------------------------------------
// SingLyrics()
//
// Causes the caller to sing line number nLine (starting at 0)
// of the song recorded on oLyrics, and delay-calls itself to
// continue the song.
// nNumLines is the number of lines recorded.
// nRounds is the number of rounds remaining in the song.
//
void SingLyrics(int nLine, int nNumLines, object oLyrics, int nRounds)
{
    // Get the line to sing.
    string sLine = "";
    if ( nLine < nNumLines )
        // Get the indicated line.
        sLine = GetLocalString(oLyrics, LYRICS_LOCAL_LINE + IntToString(nLine));
    else if ( nRounds < nNumLines )
        // Not enough time for an encore. Supply some filler lines.
        switch ( Random(4) )
        {
            case 0: sLine = "Bum-ba-ditty-dum-bum-bump";  break;
            case 1: sLine = "Laaa...diddy-daaaa...da-da"; break;
            case 2: sLine = "Humm... Mmm... Mm... Mm..."; break;
            case 3: sLine = "*instrumental*";             break;
        }
    else if ( nRounds == nNumLines )
    {
        // Just enough time for an encore. Start from the beginning.
        nLine = 0;
        sLine = GetLocalString(oLyrics, LYRICS_LOCAL_LINE + "0");
    }
    else // nRounds > nNumLines
    {
        // Plenty of time for an encore. Provide an interim line.
        nLine = -1;
        if ( Random(2) )
            sLine = "Next verse, same as the first!";
        else
            sLine = ColorTokenShout() + "One more time!" + ColorTokenEnd();
    }

    // Sing the current line.
    SpeakString(ColorToken(255, 127, 219) + "[Song] " + sLine + ColorTokenEnd());

    // Recurse. (Decrement nRounds and increment nLine.)
    if ( --nRounds > 0 )
        DelayCommand(6.0, SingLyrics(nLine+1, nNumLines, oLyrics, nRounds));
}


//----------------------------------------------------------
// StartLyrics()
//
// Causes the caller to start singing lyrics for a Bard or
// Curse song.
// nRounds is the number of rounds the song will last.
// bCurse is TRUE if the Song is a Curse Song.
//
// Entry point to lyric functions from the Song scripts.
//
void StartLyrics(int nRounds, int bCurse=FALSE)
{
    object oSelf = OBJECT_SELF;

    // Make sure the duration is valid.
    if ( nRounds <= 0 )
        return;

    // Abort if we're already singing.
    if ( GetLocalInt(oSelf, "TK_SONG_Singing") )
        return;

    // Get the item storing lyrics.
    string sLyricsTag = bCurse ? CURSE_TAG : LYRICS_TAG;
    object oLyrics = GetItemInInventoryByTag(sLyricsTag, oSelf, TRUE);
    if ( oLyrics == OBJECT_INVALID )
        // No lyrics found, so abort.
        return;

    // Get the number of lines recorded.
    int nNumLines = GetLocalInt(oLyrics, LYRICS_LOCAL_COUNT);
    if ( nNumLines <= 0 )
        // No lyrics recorded, so abort.
        return;

    // Start the song.
    SingLyrics(0, nNumLines, oLyrics, nRounds);

    // Prevent another set of lyrics from showing up until the current set is done.
    SetLocalInt(oSelf, "TK_SONG_Singing", TRUE);
    DelayCommand(RoundsToSeconds(nRounds) - 2.0, DeleteLocalInt(oSelf, "TK_SONG_Singing"));
}


//----------------------------------------------------------
// GetItemInInventoryByTag()
//
// Returns the first item encountered in the inventory of oSource
// that has tag sTag.
// Returns OBJECT_INVALID if no matching item is found.
//
// If bExcludeSubContainers is TRUE, then items in bags, etc. are
// skipped.
//
object GetItemInInventoryByTag(string sTag, object oSource=OBJECT_SELF, int bExcludeSubContainers=FALSE)
{
    // Loop through the items in oSource's inventory.
    object oItem = GetFirstItemInInventory(oSource);
    while ( oItem != OBJECT_INVALID )
    {
        // Check for a match.
        if ( GetTag(oItem) == sTag )
            // Return this item.
            return oItem;

        // Check for a container whose contents should be skipped.
        if ( GetHasInventory(oItem)  &&  bExcludeSubContainers )
        {
            // Go through this container's inventory.
            object oContained = GetFirstItemInInventory(oItem);
            while ( oContained != OBJECT_INVALID )
            {
                // Skip oContained in oSource's inventory.
                GetNextItemInInventory(oSource);
                // Update the loop.
                oContained = GetNextItemInInventory(oItem);
            }
        }

        // Update the loop.
        oItem = GetNextItemInInventory(oSource);
    }

    // No matching item found.
    return OBJECT_INVALID;
}

