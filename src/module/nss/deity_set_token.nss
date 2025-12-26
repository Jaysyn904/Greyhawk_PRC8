// A "dummy" starting conditional, used to make sure custom tokens 270-279
// are correctly set for the current NPC speaker.

// 270 = deity name
// 271 = deity title
// 272 = deity description
// 273 = cleric domains
// 274 = cleric alignments
// 275 = no longer used
// 276 = "his" or "her"
// 277 = not used yet
// 278 = not used yet
// 279 = not used yet

#include "deityconv_inc"


int StartingConditional()
{
    SetupDeityConversationTokens(GetDeityIndex(OBJECT_SELF));
    return TRUE;
}

