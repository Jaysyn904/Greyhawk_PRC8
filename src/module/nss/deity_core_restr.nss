///////////////////////////////////////////////////////////////////////////////
// deity_core_restr.nss
//
// Created by: The Krit
// Date: 11/06/06
// Revised: 06/22/17
///////////////////////////////////////////////////////////////////////////////
//
// Core functions for pantheon implementation. Modify this file at your own
// risk!
//
// (If you don't know what you're doing, don't modify this file.)
//
///////////////////////////////////////////////////////////////////////////////
//
// To use:
//
// Call CheckClericAlignment() to see if a cleric meets the deity's alignment
// requirement.
//
// Call CheckClericDomains() to see if a cleric meets the deity's domain
// requirement.
//
// Call CheckClericRace() to see if a cleric meets the deity's race and
// subrace requirements.
//
///////////////////////////////////////////////////////////////////////////////
// NOTES:
//
// There is special handling for Lolth (in other files) that requires her
// clerics to be female. This requirement could be added in a generic fashion
// like the other cleric checks, but as long as there is but one special case,
// there is insufficient need to justify writing generic code.
///////////////////////////////////////////////////////////////////////////////


#include "deity_core_defs"
#include "prc_inc_racial"

///////////////////////////////////////////////////////////////////////////////
// FUNCTION PROTOTYPES:
///////////////////////////////////////////////////////////////////////////////

// Returns TRUE iff deity nDeity accepts clerics of oPC's alignment.
int CheckClericAlignment(object oPC, int nDeity);

// Returns TRUE iff deity nDeity accepts clerics with oPC's domains.
// More precisely, returns TRUE iff the deity has no domain requirement or
// oPC possesses two domains from the deity's list. (If the list contains a
// duplicate, having that one duplicated domain will count as possessing two.)
int CheckClericDomains(object oPC, int nDeity);

// Returns TRUE iff deity nDeity accepts clerics of oPC's race.
// If the deity has a subrace specified, returns true if nDeity accepts oPC's
// race AND subrace. The subrace comparison is case-insensitive.
int CheckClericRace(object oPC, int nDeity);

// Returns TRUE if oCreature has the domain feat nDomain.
// This differs from GetHasFeat in that it is able to detect feats that have
// expended their uses per day.
int HasDomain(int nDomain, object oCreature=OBJECT_SELF);


///////////////////////////////////////////////////////////////////////////////
// FUNCTION DEFINITIONS:
///////////////////////////////////////////////////////////////////////////////


///////////////////////////////////////////////////////////////////////////////
// CheckClericAlignment()
//
// Returns TRUE iff deity nDeity accepts clerics of oPC's alignment.
int CheckClericAlignment(object oPC, int nDeity)
{
    // Get the list of accepted alignments.
    string sAlignments = GetLocalString(GetModule(), CLERIC_ALIGNMENT + IntToHexString(nDeity));

    // Check for universal acceptance.
    if ( sAlignments == "" )
        return TRUE;

    // Get the cleric's alignment.
    int nLawChaos = GetAlignmentLawChaos(oPC);
    int nGoodEvil = GetAlignmentGoodEvil(oPC);

    // Loop through the list of alignments.
    while ( sAlignments != "" )
    {
        // Check for a match.
        if ( nLawChaos == StringToInt(GetStringLeft(sAlignments, 10)) &&
             nGoodEvil == StringToInt(GetSubString(sAlignments, 10, 10)) )
            // This deity accepts this alignment.
            return TRUE;
        // Proceed to the next alignment. (Remove the leftmost 20 characters.)
        sAlignments = GetStringRight(sAlignments, GetStringLength(sAlignments)-20);
    }

    // If we get to this point, this alignment is not accepted by nDeity.
    return FALSE;
}


////////////////////////////
// CheckClericDomains()
//
// Returns TRUE iff deity nDeity accepts clerics with oPC's domains.
//
// More precisely, returns TRUE iff the deity has no domain requirement or
// oPC possesses two domains from the deity's list. (If the list contains a
// duplicate, having that one duplicated domain will count as possessing two.)
int CheckClericDomains(object oPC, int nDeity)
{
    // Get the list of accepted domains.
    string sDomains = GetLocalString(GetModule(), CLERIC_DOMAIN + IntToHexString(nDeity));

    // Check for universal acceptance.
    if ( sDomains == "" )
        return TRUE;

    // Count of the number of listed domains possessed.
    int nCount = 0;

    // Loop through the list of domains (with a short-circuit).
    while ( sDomains != ""  &&  nCount < 2 )
    {
        // Check for a match.
        if ( HasDomain(StringToInt(GetStringLeft(sDomains, 10)), oPC) )
            // Increase the count.
            nCount++;

        // Proceed to the next domain. (Remove the leftmost 10 characters.)
        sDomains = GetStringRight(sDomains, GetStringLength(sDomains)-10);
    }

    // We need (at least) two domains from the list to be accepted.
    return nCount >= 2;
}


///////////////////////////////////////////////////////////////////////////////
// CheckClericRace()
//
// Returns TRUE iff deity nDeity accepts clerics of oPC's race.
//
// If the deity has a subrace specified, returns true if nDeity accepts oPC's
// race AND subrace. The subrace comparison is case-insensitive.
int CheckClericRace(object oPC, int nDeity)
{
    // BEGIN SUBRACE CHECK.
    // Get the subrace requirement.
    string sSubrace = GetStringUpperCase(
                        GetLocalString(GetModule(),
                                       CLERIC_SUBRACE + IntToHexString(nDeity)) );
    // If a subrace is required.
    if ( sSubrace != "" )
        // If oPC's subrace does not match.
        if ( GetStringUpperCase(GetSubRace(oPC)) != sSubrace )
            // Wrong subrace; no need to check the race.
            return FALSE;
    // END SUBRACE CHECK.

    // Get the list of accepted races.
    string sRaces = GetLocalString(GetModule(), CLERIC_RACE + IntToHexString(nDeity));

    // Check for universal acceptance.
    if ( sRaces == "" )
        return TRUE;

    // Get the cleric's race.
    int nRace = MyPRCGetRacialType(oPC);

    // Loop through the list of races.
    while ( sRaces != "" )
    {
        // Check for a match.
        if ( nRace == StringToInt(GetStringLeft(sRaces, 10)) )
            // This deity accepts this race.
            return TRUE;

        // Proceed to the next race. (Remove the leftmost 10 characters.)
        sRaces = GetStringRight(sRaces, GetStringLength(sRaces)-10);
    }

    // If we get to this point, this race is not accepted by nDeity.
    return FALSE;
}


/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// HasDomain()
//
// Returns TRUE if oCreature has the domain feat nDomain.
// This differs from GetHasFeat in that it is able to detect feats that have
// expended their uses per day.
int HasDomain(int nDomain, object oCreature=OBJECT_SELF)
{
    // We'll try the simple test first, as it handles many cases and has no
    // risk of side-effects.
    if ( GetHasFeat(nDomain, oCreature) )
        return TRUE;

    // GetHasFeat tests for having the feat *and the feat is usable*. Let's
    // get around that second part by trying to make the feat usable.
    IncrementRemainingFeatUses(oCreature, nDomain);
    int bHasFeat = GetHasFeat(nDomain, oCreature);
    DecrementRemainingFeatUses(oCreature, nDomain);
    return bHasFeat;
}

