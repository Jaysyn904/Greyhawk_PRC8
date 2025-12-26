///////////////////////////////////////////////////////////////////////////////
// deity_example.nss
//
// Created by: The Krit
// Date: 11/06/06
///////////////////////////////////////////////////////////////////////////////
//
// This file includes some example functions that show some of the things that
// can be done with the functions in deity_include.nss.
//
// These are just examples, and might be unsuitable for your purposes. If you
// find they work for you as is, I suggest copying them to another file (maybe
// even to deity_include) so that if your needs change, you do not overwrite
// these examples. Just a tip though; changing this script will not break the
// system. ;)
//
///////////////////////////////////////////////////////////////////////////////
//
// Current examples:
//
// Call GiveHolySymbol() to create the holy symbol of a PC's deity on the
// PC.
//
// Call SetPlayerSpawnLoc() to set a local variable on a PC that contains
// the tag of the location where the PC should spawn, based on the PC's deity.
// (To actually spawn at that location requires additional scripting.)
//
// Call Swear() to have a PC say an epithet appropriate for the PC's deity.
//
///////////////////////////////////////////////////////////////////////////////


#include "deity_include"


///////////////////////////////////////////////////////////////////////////////
// FUNCTION PROTOTYPES:
///////////////////////////////////////////////////////////////////////////////

// Gives new clerics their holy symbols.
// This assumes the tag of each holy symbol is "HolySymbol", which I am told
// is the same assumption HCR uses.
void GiveHolySymbol(object oPC);

// Gives oPC the effect of faithfully praying at the temple of nDeity.
void RewardFaithfulness(object oPC, int nDeity);

// Returns the tag marking oPC's start location based upon oPC's deity.
// If the deity is unknown, a default location will be returned.
// If the deity is known but has no start location set, "" will be returned.
string GetPlayerSpawnTag(object oPC);

// Causes oPC's to say an epithet appropriate for the PC's deity.
void Swear(object oPC, int bUseActionQueue=FALSE);



///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
// FUNCTION DEFINITIONS:
///////////////////////////////////////////////////////////////////////////////



///////////////////////////////////////////////////////////////////////////////
// GiveHolySymbol()
//
// Gives new clerics their holy symbols.
//
// This assumes the tag of each holy symbol is "HolySymbol", which I am told
// is the same assumption HCR uses.
void GiveHolySymbol(object oPC)
{
    // Check for an existing holy symbol.
    if ( GetIsObjectValid(GetItemPossessedBy(oPC, "HolySymbol")) )
        // No double-dipping!
        return;

    // Get oPC's deity's index.
    int nDeity = GetDeityIndex(oPC);

    // Abort if the deity is unknown.
    if ( nDeity < 0 )
        return;

    // Give oPC the appropriate holy symbol.
    CreateItemOnObject(GetDeityHolySymbol(nDeity), oPC);
}


///////////////////////////////////////////////////////////////////////////////
// RewardFaithfulness()
//
// Gives oPC the effect of faithfully praying at the temple of nDeity.
//
void RewardFaithfulness(object oPC, int nDeity)
{
    // Benefits are only given to followers.
    if ( GetDeityIndex(oPC) == nDeity )
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, GetDeityTempleEffect(nDeity),
                            oPC, HoursToSeconds(12));
}


///////////////////////////////////////////////////////////////////////////////
// GetPlayerSpawnTag()
//
// Returns the tag marking oPC's start location based upon oPC's deity.
// This is a different mechanism than what was used by Vuldrik's system (WoG's
// old system) because using a return value has much less overhead than using a
// local variable to accomplish the same thing.
//
string GetPlayerSpawnTag(object oPC)
{
    // Fairly straight-forward. This is just a wrapper so the parameter can
    // be the PC rather than the PC's deity.
    return GetDeitySpawnLoc(GetDeityIndex(oPC));
}




///////////////////////////////////////////////////////////////////////////////
// Swear()
//
// Causes oPC's to say an epithet appropriate for the PC's deity.
void Swear(object oPC, int bUseActionQueue=FALSE)
{
    // Get the PC's deity's epithet.
    string sSwear = GetDeitySwear(GetDeityIndex(oPC));

    // Check for a null entry.
    if ( sSwear == "" )
        // Fill in the generic entry. Assumes SetDeitySwear(-1, "something")
        // was called. (See deity_onload.)
        sSwear = GetDeitySwear(-1);

    // Yell it out (figuratively speaking, not the actual SHOUT channel).
    if ( bUseActionQueue )
        AssignCommand(oPC, ActionSpeakString(sSwear));
    else
        AssignCommand(oPC, SpeakString(sSwear));
}

